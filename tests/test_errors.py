"""本文に書き間違いがあるとき、変換が止まり、原因を表示することを確かめる

使い方: make test
"""
import subprocess
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
FRONT_MATTER = '---\ntitle: 題目\nstudent-id: 0103099\nbibliography: cite-samples.yaml\n---\n\n'
FIGURE = '![題](assets/300_100.png)'
TABLE = '| a |\n|---|\n| 1 |\n\n: 題'
CODE = '```{%s.lua caption="題"}\nx\n```'

# 誤りのない本文。キャプションのない図と表、コードの中の [^1] は誤りではない
VALID = f"""{FIGURE}{{#fig:a}}

{TABLE} {{#tbl:a}}

{CODE % '#lst:a '}

[@fig:a]、[@tbl:a]、[@lst:a]、[@knuth1984]、`[^1]`、**本当か?**、脚注[^1]。

[^1]: 内容

![](assets/300_100.png)

| a |
|---|
| 1 |
"""

# 書き間違いのある本文と、表示に含まれる文字
INVALID = {
    '図の参照先がない': ('[@fig:none]', '[@fig:none] の参照先がありません'),
    '文献がない': ('[@none2000]', '[@none2000] の参照先がありません'),
    '脚注の内容がない': ('本文[^9]。', '[^9] の脚注の内容がありません'),
    '図のラベルがない': (FIGURE, 'キャプション「題」にラベルがありません。{#fig:'),
    '図のラベルに fig: がない': (FIGURE + '{#a}', 'キャプション「題」にラベルがありません。{#fig:'),
    '表のラベルがない': (TABLE, 'キャプション「題」にラベルがありません。{#tbl:'),
    'コードのラベルがない': (CODE % '', 'キャプション「題」にラベルがありません。{#lst:'),
    '画像のファイルがない': ('![題](assets/none.png){#fig:a}', 'assets/none.png'),
    '囲みが閉じていない': ('::: side-by-side\n' + FIGURE + '{#fig:a}', 'unclosed'),
}


class ErrorTest(unittest.TestCase):
    def build(self, text):
        """本文を変換し、成功したか、docxがあるか、表示した文字を返す"""
        with tempfile.TemporaryDirectory() as folder:
            source, docx = Path(folder, 'paper.md'), Path(folder, 'paper.docx')
            source.write_text(text, encoding='utf-8')
            result = subprocess.run(['make', 'build', f'INPUT={source}', f'OUTPUT_FILE={docx}'], cwd=ROOT,
                                    stdout=subprocess.PIPE, stderr=subprocess.STDOUT, encoding='utf-8')
            return result.returncode == 0, docx.exists(), result.stdout

    def test_valid(self):
        succeeded, exists, output = self.build(FRONT_MATTER + VALID)
        self.assertTrue(succeeded and exists, output)

    def test_invalid(self):
        for name, (text, message) in INVALID.items():
            with self.subTest(name):
                succeeded, exists, output = self.build(FRONT_MATTER + text + '\n')
                self.assertFalse(succeeded or exists, output)
                self.assertIn(message, output)

    def test_student_id(self):
        succeeded, exists, output = self.build('---\ntitle: 題目\n---\n\n本文。\n')
        self.assertFalse(succeeded or exists, output)
        self.assertIn('学籍番号がありません', output)


if __name__ == '__main__':
    unittest.main()
