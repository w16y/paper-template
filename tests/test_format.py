"""出力したdocxが、書式仕様（docs/thesis-format-spec.md）のとおりであることを確かめる

使い方: make test
対象は output/b-thesis-samples.docx。Wordが表示した結果は、このテストでは確かめられない
"""
import re
import unittest
import zipfile
from pathlib import Path
from xml.etree import ElementTree as ET

ROOT = Path(__file__).resolve().parent.parent
DOCX = ROOT / 'output' / 'b-thesis-samples.docx'
SPEC = ROOT / 'docs' / 'thesis-format-spec.md'

W = '{http://schemas.openxmlformats.org/wordprocessingml/2006/main}'
A = '{http://schemas.openxmlformats.org/drawingml/2006/main}'
M = '{http://schemas.openxmlformats.org/officeDocument/2006/math}'
R = '{http://schemas.openxmlformats.org/officeDocument/2006/relationships}'
DC = '{http://purl.org/dc/elements/1.1/}'

# 文字スタイルの値を計算するときに、土台にする段落スタイル
PARAGRAPH_OF = {'TOC Chapter': 'toc 1', 'Verbatim Char': 'Body Text', 'Hyperlink': 'Bibliography', 'page number': 'footer'}
MM = 1440 / 25.4  # 1mmをtwipで表した値
HALF_LINE = '180'  # 0.5行（9pt）をtwipで表した値


def spec_tables(heading):
    """仕様書の節にある表を、行のリストのリストで返す。リンクは、文字の部分を返す"""
    section = re.search(rf'^## {heading}\n(.*?)(?=^## |\Z)', SPEC.read_text(encoding='utf-8'), re.M | re.S).group(1)
    tables, rows = [], []
    for line in section.splitlines() + ['']:
        if line.startswith('|'):
            text = re.sub(r'\[(.*?)\]\(.*?\)', r'\1', line)
            rows.append([cell.strip() for cell in text.strip('|').split('|')])
        elif rows:
            tables.append([row for row in rows[2:]])
            rows = []
    return tables


class Docx:
    def __init__(self, path):
        with zipfile.ZipFile(path) as archive:
            read = lambda name: ET.fromstring(archive.read(name))
            self.document = read('word/document.xml')
            self.styles = read('word/styles.xml')
            self.settings = read('word/settings.xml')
            self.numbering = read('word/numbering.xml')
            self.footer = read('word/footer1.xml')
            self.properties = read('docProps/core.xml')
            theme = read('word/theme/theme1.xml')
        self.body = self.document.find(W + 'body')
        self.theme = {}
        for kind in ('major', 'minor'):
            fonts = theme.find(f'.//{A}{kind}Font')
            self.theme[kind + 'HAnsi'] = fonts.find(A + 'latin').get('typeface')
            self.theme[kind + 'EastAsia'] = fonts.find(f"{A}font[@script='Jpan']").get('typeface')
        used = {e.get(W + 'val') for e in self.document.iter() if e.tag in (W + 'pStyle', W + 'rStyle', W + 'tblStyle')}
        used |= {e.get(W + 'val') for e in self.footer.iter() if e.tag in (W + 'pStyle', W + 'rStyle')}
        self.by_id, self.by_name = {}, {}
        for style in self.styles.iter(W + 'style'):
            style_id, name = style.get(W + 'styleId'), style.find(W + 'name').get(W + 'val')
            self.by_id[style_id] = style
            # 同じ名前のスタイルが複数あるときは、文書が使っているものを選ぶ
            if name not in self.by_name or style_id in used:
                self.by_name[name] = style

    def chain(self, name):
        """スタイルを、基準にしているスタイルから順に返す"""
        style, result = self.by_name[name], []
        while style is not None:
            result.insert(0, style)
            based_on = style.find(W + 'basedOn')
            style = self.by_id[based_on.get(W + 'val')] if based_on is not None else None
        return result

    def apply(self, props, rpr):
        """文字の書式rPrを、計算中の値propsに重ねる"""
        if rpr is None:
            return
        fonts = rpr.find(W + 'rFonts')
        if fonts is not None:
            for slot in ('ascii', 'eastAsia'):
                theme, plain = fonts.get(f'{W}{slot}Theme'), fonts.get(W + slot)
                if theme:
                    props[slot] = self.theme[theme]
                elif plain:
                    props[slot] = plain
        bold = rpr.find(W + 'b')
        if bold is not None:
            props['bold'] = bold.get(W + 'val') not in ('0', 'false')
        size = rpr.find(W + 'sz')
        if size is not None:
            props['size'] = int(size.get(W + 'val')) / 2

    def character(self, name):
        """スタイルを適用した文字の、フォント、太さ、大きさを返す"""
        props = {'bold': False}
        self.apply(props, self.styles.find(f'{W}docDefaults/{W}rPrDefault/{W}rPr'))
        style = self.by_name[name]
        kind = style.get(W + 'type')
        paragraph = name if kind == 'paragraph' else PARAGRAPH_OF.get(name, 'Compact')
        for base in self.chain(paragraph):
            self.apply(props, base.find(W + 'rPr'))
        if kind == 'character':
            for base in self.chain(name):
                self.apply(props, base.find(W + 'rPr'))
        if kind == 'table':
            self.apply(props, style.find(f"{W}tblStylePr[@{W}type='firstRow']/{W}rPr"))
        return props

    def spacing(self, name):
        """段落スタイルの段落前後と行の高さを返す"""
        props = dict(self.styles.find(f'{W}docDefaults/{W}pPrDefault/{W}pPr/{W}spacing').attrib)
        for base in self.chain(name):
            spacing = base.find(f'{W}pPr/{W}spacing')
            if spacing is not None:
                props.update(spacing.attrib)
        return {key.replace(W, ''): value for key, value in props.items()}

    def paragraph(self, name):
        """段落スタイルの段落の書式を、要素名から要素への辞書で返す"""
        props = {}
        for base in self.chain(name):
            for element in base.findall(f'{W}pPr/*'):
                props[element.tag.replace(W, '')] = element
        return props

    def align(self, name):
        return self.paragraph(name)['jc'].get(W + 'val')

    def style_name(self, paragraph):
        style = paragraph.find(f'{W}pPr/{W}pStyle')
        return self.by_id[style.get(W + 'val')].find(W + 'name').get(W + 'val') if style is not None else None

    def text(self, paragraph, tag=W + 't'):
        return ''.join(t.text or '' for t in paragraph.iter(tag))


class FormatTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.docx = Docx(DOCX)
        cls.paragraphs = [(cls.docx.style_name(p), p) for p in cls.docx.body.iter(W + 'p')]

    def test_fonts(self):
        typefaces, *tables = spec_tables('フォント')
        typeface = {face: font for face, font, _ in typefaces}
        weight = {'標準': False, '太字': True}
        for table in tables:
            for use, styles, face, bold, size in table:
                if styles == 'なし':
                    continue
                for style in styles.split('、'):
                    with self.subTest(use=use, style=style):
                        actual = self.docx.character(style)
                        self.assertEqual(actual['eastAsia'], typeface[face])
                        self.assertEqual(actual['ascii'], typeface[face])
                        self.assertEqual(actual['bold'], weight[bold])
                        self.assertEqual(f"{actual['size']:g}pt", size)

    def test_math_font(self):
        font = {face: font for face, font, _ in spec_tables('フォント')[0]}['数式']
        self.assertEqual(self.docx.settings.find(f'{M}mathPr/{M}mathFont').get(M + 'val'), font)
        runs = list(self.docx.body.iter(M + 'r'))
        self.assertTrue(runs)
        for run in runs:
            self.assertEqual(run.find(f'{W}rPr/{W}rFonts').get(W + 'ascii'), font)

    def test_page(self):
        sections = list(self.docx.body.iter(W + 'sectPr'))
        self.assertEqual(len(sections), 3)
        for section in sections:
            size, margin, grid = (section.find(W + tag) for tag in ('pgSz', 'pgMar', 'docGrid'))
            width, height = int(size.get(W + 'w')), int(size.get(W + 'h'))
            self.assertEqual((round(width / MM), round(height / MM)), (210, 297))
            top, bottom, left, right, footer = (int(margin.get(W + key)) for key in ('top', 'bottom', 'left', 'right', 'footer'))
            self.assertEqual([round(v / MM) for v in (top, bottom, left, right)], [35, 30, 30, 30])
            self.assertEqual(round(footer / MM, 1), 12.7)
            self.assertEqual(grid.get(W + 'type'), 'linesAndChars')
            pitch = int(grid.get(W + 'linePitch'))
            self.assertEqual(pitch / 20, 18)
            self.assertEqual((height - top - bottom) // pitch, 36)
            character = 10.5 * 20 + int(grid.get(W + 'charSpace')) * 20 / 4096
            self.assertEqual(round((width - left - right) / character), 40)

    def test_page_number(self):
        *front, body = self.docx.body.iter(W + 'sectPr')
        for section in front:
            self.assertIsNone(section.find(W + 'footerReference'))
        self.assertIsNotNone(body.find(W + 'footerReference'))
        self.assertEqual(body.find(W + 'pgNumType').get(W + 'start'), '1')
        self.assertIn('PAGE', ''.join(e.text for e in self.docx.footer.iter(W + 'instrText')))

    def test_cover(self):
        names = [name for name, _ in self.paragraphs[:6]]
        self.assertEqual(names, ['Document Type', 'Title', 'Subtitle', 'Affiliation', 'Student ID', 'Author'])
        self.assertEqual(self.docx.text(self.paragraphs[4][1]), '学籍番号 0103099')
        frame = lambda name: [s.find(f'{W}pPr/{W}framePr') for s in self.docx.chain(name) if s.find(f'{W}pPr/{W}framePr') is not None][-1]
        for name in ('Affiliation', 'Student ID', 'Author'):
            self.assertEqual((frame(name).get(W + 'vAnchor'), frame(name).get(W + 'yAlign')), ('margin', 'bottom'))
        self.assertEqual(self.docx.spacing('Title')['beforeLines'], '600')
        self.assertEqual(self.docx.spacing('Subtitle')['beforeLines'], '100')
        self.assertEqual(self.docx.spacing('Affiliation')['afterLines'], '300')
        self.assertEqual(self.docx.spacing('Student ID')['afterLines'], '0')
        self.assertEqual(self.docx.spacing('Author')['afterLines'], '200')
        for name in names:
            self.assertEqual(self.docx.align(name), 'center', name)
        squeeze = lambda text: text.replace(' ', '')
        for tag, index in (('title', 1), ('creator', 5)):
            self.assertEqual(squeeze(self.docx.properties.find(DC + tag).text), squeeze(self.docx.text(self.paragraphs[index][1])))

    def test_headings(self):
        patterns = {'heading 1': r'第\d+章　\S', 'heading 2': r'\d+\.\d+　\S', 'heading 3': r'\d+\.\d+\.\d+　\S'}
        unnumbered = {'謝辞', '参考文献', '付録', '変換に使うコマンド'}
        count = 0
        for name, paragraph in self.paragraphs:
            text = self.docx.text(paragraph)
            if name in patterns and text not in unnumbered:
                count += 1
                self.assertRegex(text, '^' + patterns[name], text)
        self.assertTrue(count)
        for name, before in (('heading 1', '100'), ('heading 2', '50'), ('heading 3', '50'), ('TOC Heading', '100')):
            with self.subTest(style=name):
                spacing = self.docx.spacing(name)
                self.assertEqual(spacing['beforeLines'], before)
                self.assertEqual((spacing['after'], spacing['line'], spacing['lineRule']), ('0', '360', 'exact'))
        for option in ('keepNext', 'pageBreakBefore'):
            self.assertIn(option, self.docx.paragraph('heading 1'))
            for name in ('heading 2', 'heading 3'):
                self.assertNotIn(option, self.docx.paragraph(name))

    def test_table_of_contents(self):
        headings = [p for name, p in self.paragraphs if name in ('heading 1', 'heading 2', 'heading 3')]
        lines = [p for name, p in self.paragraphs if name in ('toc 1', 'toc 2', 'toc 3')]
        self.assertEqual(len(lines), len(headings))
        bookmarks = {b.get(W + 'name') for b in self.docx.body.iter(W + 'bookmarkStart')}
        for line, heading in zip(lines, headings):
            link = line.find(W + 'hyperlink')
            self.assertIn(link.get(W + 'anchor'), bookmarks)
            self.assertEqual(self.docx.text(link), self.docx.text(heading))
            self.assertIn('PAGEREF ' + link.get(W + 'anchor'), line.find(f'.//{W}fldSimple').get(W + 'instr'))
        indent = lambda name: self.docx.by_name[name].find(f'{W}pPr/{W}ind').get(W + 'leftChars')
        self.assertEqual((indent('toc 2'), indent('toc 3')), ('100', '200'))
        for name in ('toc 1', 'toc 2', 'toc 3'):
            tab = self.docx.paragraph(name)['tabs'].find(W + 'tab')
            self.assertEqual((tab.get(W + 'val'), tab.get(W + 'leader')), ('right', 'middleDot'), name)
        chapter = self.docx.by_name['TOC Chapter'].get(W + 'styleId')
        for name, line in self.paragraphs:
            if name == 'toc 1':
                for run in line.find(W + 'hyperlink').findall(W + 'r'):
                    if run.find(W + 't') is not None:
                        self.assertEqual(run.find(f'{W}rPr/{W}rStyle').get(W + 'val'), chapter)

    def test_math_page_break(self):
        keeps = lambda p: p.find(f'{W}pPr/{W}keepNext') is not None
        positions = [i for i, (name, _) in enumerate(self.paragraphs) if name == 'Display Math']
        self.assertTrue(positions)
        for i in positions:
            (lead, paragraph), (_, spacer) = self.paragraphs[i - 2], self.paragraphs[i - 1]
            self.assertIn(lead, ('Body Text', 'First Paragraph'))
            self.assertTrue(keeps(paragraph))
            self.assertTrue(keeps(spacer))

    def is_space(self, paragraph):
        """高さを0.5行に固定した、空の段落かどうか"""
        spacing = paragraph.find(f'{W}pPr/{W}spacing')
        return (paragraph.tag == W + 'p' and paragraph.find(W + 'r') is None and spacing is not None
                and (spacing.get(W + 'line'), spacing.get(W + 'lineRule')) == (HALF_LINE, 'exact'))

    def test_math(self):
        spacing = self.docx.spacing('Display Math')
        self.assertEqual((spacing['line'], spacing['lineRule']), ('240', 'auto'))
        positions = [i for i, (name, _) in enumerate(self.paragraphs) if name == 'Display Math']
        for number, i in enumerate(positions, 1):
            self.assertTrue(self.is_space(self.paragraphs[i - 1][1]))
            self.assertTrue(self.is_space(self.paragraphs[i + 1][1]))
            self.assertTrue(self.docx.text(self.paragraphs[i][1], M + 't').endswith(f'({number})'))
            self.assertIn(f'式{number}', self.docx.text(self.paragraphs[i - 2][1]))
        for name, paragraph in self.paragraphs:
            if name != 'Source Code':
                self.assertNotRegex(self.docx.text(paragraph), r'(図|表|式|コード)[ \xa0]\d')

    def test_body(self):
        body = self.docx.paragraph('Body Text')
        self.assertEqual(self.docx.align('Body Text'), 'both')
        self.assertEqual(body['ind'].get(W + 'firstLineChars'), '100')
        spacing = self.docx.spacing('Body Text')
        self.assertEqual((spacing.get('before', '0'), spacing['after']), ('0', '0'))
        attributes = lambda props: {tag: element.attrib for tag, element in props.items()}
        self.assertEqual(attributes(self.docx.paragraph('First Paragraph')), attributes(body))
        spacing = self.docx.spacing('Compact')
        self.assertEqual((int(spacing['before']) / 20, int(spacing['after']) / 20), (1.8, 1.8))
        frame = next(p for p in self.docx.footer.iter(W + 'p') if p.find(f'.//{W}instrText') is not None).find(f'{W}pPr/{W}framePr')
        self.assertEqual((frame.get(W + 'hAnchor'), frame.get(W + 'xAlign')), ('margin', 'center'))

    def test_figures(self):
        figure = self.docx.paragraph('Captioned Figure')
        self.assertEqual(self.docx.align('Captioned Figure'), 'center')
        self.assertEqual(self.docx.spacing('Captioned Figure')['beforeLines'], '50')
        self.assertIn('keepNext', figure)
        self.assertEqual(self.docx.align('Image Caption'), 'center')
        self.assertEqual(self.docx.spacing('Image Caption')['afterLines'], '50')
        positions = [i for i, (name, _) in enumerate(self.paragraphs) if name == 'Captioned Figure']
        self.assertTrue(positions)
        for i in positions:
            self.assertEqual(self.paragraphs[i + 1][0], 'Image Caption')
            self.assertRegex(self.docx.text(self.paragraphs[i + 1][1]), r'^図\d+　\S')
        side_by_side = self.docx.by_name['Figure Table']
        self.assertEqual(side_by_side.find(f'{W}tcPr/{W}vAlign').get(W + 'val'), 'bottom')
        self.assertIn(side_by_side.get(W + 'styleId'), {e.get(W + 'val') for e in self.docx.body.iter(W + 'tblStyle')})
        blocks = list(self.docx.body)
        between = [blocks[i] for i in range(1, len(blocks) - 1) if blocks[i - 1].tag == blocks[i + 1].tag == W + 'tbl']
        self.assertTrue(between)
        for paragraph in between:
            spacing = paragraph.find(f'{W}pPr/{W}spacing')
            self.assertEqual((int(spacing.get(W + 'line')) / 20, spacing.get(W + 'lineRule')), (0.7, 'exact'))

    def test_tables(self):
        self.assertEqual(self.docx.align('Table Caption'), 'center')
        self.assertEqual(self.docx.spacing('Table Caption')['beforeLines'], '50')
        self.assertIn('keepNext', self.docx.paragraph('Table Caption'))
        style = self.docx.by_name['Table']
        self.assertEqual(style.find(f'{W}tblPr/{W}jc').get(W + 'val'), 'center')
        borders = {b.tag.replace(W, ''): (b.get(W + 'val'), int(b.get(W + 'sz')) / 8) for b in style.find(f'{W}tblPr/{W}tblBorders')}
        self.assertEqual(borders, dict.fromkeys(('top', 'left', 'bottom', 'right', 'insideH', 'insideV'), ('single', 0.5)))
        for side in ('left', 'right'):
            self.assertEqual(int(style.find(f'{W}tblPr/{W}tblCellMar/{W}{side}').get(W + 'w')) / 20, 5.4)
        self.assertEqual(style.find(f"{W}tblStylePr[@{W}type='firstRow']/{W}pPr/{W}jc").get(W + 'val'), 'center')
        blocks = list(self.docx.body)
        positions = [i for i, block in enumerate(blocks) if block.tag == W + 'tbl'
                     and block.find(f'{W}tblPr/{W}tblStyle').get(W + 'val') == style.get(W + 'styleId')]
        self.assertTrue(positions)
        for i in positions:
            self.assertEqual(self.docx.style_name(blocks[i - 1]), 'Table Caption')
            self.assertRegex(self.docx.text(blocks[i - 1]), r'^表\d+　\S')
            self.assertTrue(self.is_space(next(block for block in blocks[i + 1:] if block.tag == W + 'p')))
            for paragraph in blocks[i].find(W + 'tr').iter(W + 'p'):
                self.assertEqual(paragraph.find(f'{W}pPr/{W}jc').get(W + 'val'), 'center')

    def test_code(self):
        code = self.docx.paragraph('Source Code')
        spacing = self.docx.spacing('Source Code')
        self.assertEqual((spacing['line'], spacing['lineRule'], spacing['before'], spacing['after']), ('280', 'exact', '120', '120'))
        self.assertEqual((code['ind'].get(W + 'left'), code['ind'].get(W + 'right')), ('210', '210'))
        borders = {b.tag.replace(W, ''): (b.get(W + 'val'), int(b.get(W + 'sz')) / 8, b.get(W + 'space')) for b in code['pBdr']}
        self.assertEqual(borders, dict.fromkeys(('top', 'left', 'bottom', 'right'), ('single', 0.5, '4')))
        self.assertIn('keepLines', code)
        positions = [i for i, (name, _) in enumerate(self.paragraphs) if name == 'Table Caption'
                     and self.paragraphs[i + 1][0] == 'Source Code']
        self.assertTrue(positions)
        for i in positions:
            self.assertRegex(self.docx.text(self.paragraphs[i][1]), r'^コード\d+　\S')
            self.assertEqual(self.paragraphs[i + 1][1].find(f'{W}pPr/{W}spacing').get(W + 'before'), '0')
        tokens = [name for name in self.docx.by_name if name.endswith('Tok')]
        self.assertTrue(tokens)
        for name in tokens:
            for base in self.docx.chain(name):
                for tag in ('color', 'b', 'i', 'u', 'shd'):
                    self.assertIsNone(base.find(f'{W}rPr/{W}{tag}'), (name, tag))

    def test_bibliography(self):
        self.assertEqual(self.docx.align('Bibliography'), 'left')
        entries = [self.docx.text(p) for name, p in self.paragraphs if name == 'Bibliography']
        self.assertTrue(entries)
        for number, entry in enumerate(entries, 1):
            self.assertTrue(entry.startswith(f'[{number}]'), entry)
            self.assertNotRegex(entry, r'[\u3040-\u9fff],? and [\u3040-\u9fff]')
        code = self.docx.by_name['Verbatim Char'].get(W + 'styleId')
        cited = []
        for name, paragraph in self.paragraphs:
            if name in ('Bibliography', 'Source Code'):
                continue
            text = ''.join(self.docx.text(run) for run in paragraph.iter(W + 'r')
                           if getattr(run.find(f'{W}rPr/{W}rStyle'), 'attrib', {}).get(W + 'val') != code)
            for number in re.findall(r'\[(\d+)\]', text):
                if int(number) not in cited:
                    cited.append(int(number))
        self.assertEqual(cited, list(range(1, len(entries) + 1)))
        for base in self.docx.chain('Hyperlink'):
            for tag in ('color', 'u'):
                self.assertIsNone(base.find(f'{W}rPr/{W}{tag}'))

    def test_lists(self):
        used = {e.get(W + 'val') for e in self.docx.body.iter(W + 'numId')}
        abstract = {n.get(W + 'numId'): n.find(W + 'abstractNumId').get(W + 'val') for n in self.docx.numbering.iter(W + 'num')}
        definitions = {a.get(W + 'abstractNumId'): a for a in self.docx.numbering.iter(W + 'abstractNum')}
        self.assertTrue(used)
        for num_id in used:
            for level in definitions[abstract[num_id]].iter(W + 'lvl'):
                depth = int(level.get(W + 'ilvl'))
                bullet = level.find(W + 'numFmt').get(W + 'val') == 'bullet'
                hanging = 210 if bullet else 315
                indent = level.find(f'{W}pPr/{W}ind')
                with self.subTest(num=num_id, level=depth):
                    self.assertEqual(int(indent.get(W + 'hanging')), hanging)
                    self.assertEqual(int(indent.get(W + 'left')), 210 + hanging * (depth + 1))
                    if not bullet:
                        self.assertEqual(level.find(W + 'lvlText').get(W + 'val'), f'%{depth + 1}.')
                    if bullet:
                        self.assertEqual(level.find(W + 'lvlText').get(W + 'val'), '•')
                        self.assertIsNone(level.find(f'{W}rPr/{W}rFonts'))


if __name__ == '__main__':
    unittest.main()
