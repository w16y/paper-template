# 設定ファイル

原稿をdocxに変換するときに使うファイルの一覧。

## Luaフィルター

次の順に実行する。

| ファイル | 処理 |
| --- | --- |
| `_check.lua` | 未定義の参照と文献、内容のない脚注、ラベルのないキャプションがある場合に、変換を停止 |
| `_cover.lua` | YAMLフロントマターの項目から表紙を作成。表紙、目次、本文の間にセクション区切りを挿入 |
| `_pagebreak.lua` | 改ページを挿入。`nopagebreak` クラスのある見出しに目印を追加 |
| `_table.lua` | 列名を中央揃えに設定。セル内で改行。表の前後に空きを挿入 |
| `_code.lua` | コードのキャプションに段落スタイル「Table Caption」を適用 |
| `_figure.lua` | 図を横に配置 |
| `_refs.lua` | 和文の著者名をコンマで区切る |
| `_math.lua` | ディスプレイ数式に段落スタイル「Display Math」を適用。文の途中の数式を別の段落に分割。数式の前後に空きを挿入 |
| `_heading.lua` | 見出しに番号を追加 |
| `_toc-inject.lua` | 見出しから目次を作成 |

## そのほかのファイル

| ファイル | 内容 |
| --- | --- |
| `reference/` | 参照docxを構成するXML。変換の前に、Makefileが `tmp/reference.docx` にまとめる |
| `_template.openxml` | docxの本文のテンプレート |
| `_output.yaml` | 図、表、数式、コードの番号の形式 |
| `_ieee.csl` | 引用と参考文献の書式 |
| `_postprocess.sh` | Pandocが出力したdocxのXMLを変更 |
| `_pdf.applescript` | MacのWordでdocxをpdfに変換 |
