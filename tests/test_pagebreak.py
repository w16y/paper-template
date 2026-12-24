"""nopagebreak クラスを付けた章の見出しで、改ページが外れることを確かめる

使い方: make test
"""
import subprocess
import tempfile
import unittest
import xml.etree.ElementTree as ET
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
W = '{http://schemas.openxmlformats.org/wordprocessingml/2006/main}'
HEADING_1 = '10'  # 参照docxでの heading 1 のスタイルID
TEXT = """---
title: 題目
student-id: 0103099
---

[TOC]

# 改ページする章

# 改ページしない章 {.nopagebreak}

# 謝辞 {.unnumbered .nopagebreak}

# 参考文献 {.unnumbered}
"""


class PageBreakTest(unittest.TestCase):
    def test_nopagebreak(self):
        with tempfile.TemporaryDirectory() as folder:
            source, docx = Path(folder, 'paper.md'), Path(folder, 'paper.docx')
            source.write_text(TEXT, encoding='utf-8')
            subprocess.run(['make', 'build', f'INPUT={source}', f'OUTPUT_FILE={docx}'], cwd=ROOT, check=True,
                           stdout=subprocess.DEVNULL)
            xml = zipfile.ZipFile(docx).read('word/document.xml').decode('utf-8')
        self.assertNotIn('<!--', xml)
        breaks = {}
        for paragraph in ET.fromstring(xml).iter(W + 'p'):
            style = paragraph.find(f'{W}pPr/{W}pStyle')
            if style is not None and style.get(W + 'val') == HEADING_1:
                option = paragraph.find(f'{W}pPr/{W}pageBreakBefore')
                text = ''.join(t.text for t in paragraph.iter(W + 't'))
                breaks[text] = option is None or option.get(W + 'val') != '0'
        self.assertEqual(breaks, {'第1章　改ページする章': True, '第2章　改ページしない章': False,
                                  '謝辞': False, '参考文献': True})


if __name__ == '__main__':
    unittest.main()
