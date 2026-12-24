---
document-type: 卒業論文 2026年度
# 値を2行に分けるには、「|」の次の行から書き、1行目の末尾に「\」を付ける
title: |
  Markdownを用いた学術論文執筆\
  テンプレートシステムの提案
subtitle: PandocによるWord文書生成の実現  # 使わないときは、行ごと削除する
affiliation: |
  共愛学園前橋国際大学 国際社会学部\
  渡辺研究室
student-id: 0103099  # 省略できない
author: 共愛 花子
toc-depth: 3  # 目次に表示する見出しレベル（1-6）
bibliography: cite-samples.yaml  # 参考文献のファイル。自分の原稿では cite.yaml を使う
---

<!-- 記法の公式ドキュメント
     Markdown: https://pandoc.org/MANUAL.html#pandocs-markdown
     図、表、数式、コードの番号と参照: https://lierdakil.github.io/pandoc-crossref/

     見出し、箇条書き、図、表、数式、コードの前後には、空行を入れる。段落の途中では改行しない。
     このようなコメントは、docxに出力されない -->

<!-- 表紙と目次の区切り。\contentstart まで変更しない -->

\sectionbreak

[TOC]

\contentstart

<!-- 見出しは第3レベルまで使う。番号は変換するときに付くので、書かない。番号を付けない見出しには {.unnumbered} を付ける。
     {.unnumbered} を付けた章の中の節と項にも、番号は付かない。
     章の見出しの前では、自動で改ページする。改ページしないときは {.nopagebreak} を付ける。
     両方を付けるときは {.unnumbered .nopagebreak} と書く。
     章の途中で改ページするときは \newpage と書く -->

# 序論

本論文は、このテンプレートで変換した結果を示す見本であり、生成AIを使って作成した。

## 背景

卒業論文の執筆には、Microsoft Wordが使われることがある。Wordでは、本文と書式を同じ画面で編集し、同じファイルに保存する。

<!-- 引用は、cite.yaml に文献を加え、id を使って [@id] と書く。複数の文献は [@id1; @id2] と書く。
     文献は、cite-samples.yaml から種類の近い例をコピーし、cite.yaml の references: の下に、行頭の空白を変えずに貼り付ける。
     id は、ほかの文献と重複しない半角英数字にし、著者、題名、発行年などを書き換える。
     参考文献の一覧には、本文で引用した文献だけが、引用した順に出力される -->

LaTeX[@lamport1994]やMarkdown[@gruber2004]では、書式を本文と別に定義できる。Markdownで書いた本文は、Pandocでdocxに変換できる[@macfarlane2026]。

## 目的

本論文の目的は、Markdownで本文を書き、卒業論文の書式に合わせたdocxを出力するテンプレートを作ることである。表紙、目次、図表番号、相互参照、参考文献の一覧は、変換するときに生成する。

# 関連技術・サービス

本章では、本論文に関係する文書作成の技術を説明する。

## LaTeX

LaTeXは、組版システムTeX[@knuth1984]のマクロパッケージである[@lamport1994]。文書の構造を本文に命令で書くと、見出しや図表の番号が自動で付く。出力形式はDVIやPDFである。

## Markdown

Markdownは、2004年に公開された軽量マークアップ言語である[@gruber2004]。見出しや箇条書きを記号で表し、プレーンテキストのままでも読みやすいように設計されている。

## Pandoc

Pandocは、多数の文書形式を相互に変換するツールである[@macfarlane2026]。独自に拡張したMarkdownを読み込み、引用、脚注、数式を扱える。docxを出力するときは、参照用のdocxに定義したスタイルを使う。Luaで書いたフィルターで、変換の途中の文書を加工できる。

<!-- 表は、ラベルを {#tbl:ラベル} で付け、[@tbl:ラベル] で参照する。セルの中の改行は <br> と書く。
     1行が全角36文字を超える表は、本文の幅になり、列幅は区切り行の文字数の比になる -->

Pandocが読み込めるMarkdownの形式[@macfarlane2026]を[@tbl:formats]に示す。本テンプレートは、既定の形式である `markdown` を使う。

| 形式名              | 対応するMarkdown                          |
| :------------------ | :---------------------------------------- |
| `markdown`          | Pandoc's Markdown[@macfarlane2026]        |
| `commonmark`        | CommonMark[@commonmark2024]               |
| `commonmark_x`      | CommonMarkとPandocの拡張[@macfarlane2026] |
| `gfm`               | GitHub Flavored Markdown[@gfm2019]        |
| `markdown_strict`   | 2004年に公開されたMarkdown[@gruber2004]   |
| `markdown_mmd`      | MultiMarkdown[@multimarkdown2023]         |
| `markdown_phpextra` | PHP Markdown Extra[@phpextra]             |

: Pandocが読み込めるMarkdownの形式 {#tbl:formats}

## R Markdown

R Markdownは、Rのコードと本文を1つのファイルに書き、コードの実行結果を含む文書を作るツールである[@xie2018]。出力にはPandocを使う。

# 関連研究

プレーンテキストで論文を書く方法として、MarkdownとPandocを使う手順が解説されている[@tenen2014]。利点として、特定のワープロソフトに依存しないことと、長期間の保存に適していることが挙げられている。

社会科学の分野では、テキストエディター、Quarto、Git、Rなどを使う研究の進め方が解説されている[@healy2026]。プレーンテキストのファイルに対する操作を、再現と検証ができる形で組み立てる考え方が示されている。

本論文は、これらの方法を、卒業論文の書式に合わせたdocxの出力に適用する。

# 提案手法

## 設計方針

本テンプレートは、次の方針で設計した。

- 本文はMarkdownで書き、書式は参照用のdocxに定義する
- 表紙は、YAMLフロントマターの項目からLuaフィルターで作る
- Markdownで表せない目次、改ページ、図の横並びは、PandocのDivとLuaフィルターで補う
- 参考文献はCSL-YAML形式で管理し、引用の書式はCSLで指定する

<!-- 図は、画像を assets/ に置き、ラベルを {#fig:ラベル} で付け、[@fig:ラベル] で参照する。
     画像は、SVGか、300dpi以上のPNGまたはJPEGを使う。width は、本文の幅に対する割合である。
     ラベルがあっても「参照先がありません」と表示されるときは、図の前に空行があることを確認する。
     他の文献の図や表は、キャプションの末尾に（[@id] 図3より引用）のように出典を書く -->

執筆の流れを[@fig:workflow]に示す。本テンプレートは、このうち論文の執筆から提出までを対象にする。

![卒業論文の執筆の流れ](assets/sample_figure.svg){#fig:workflow width=80%}

## 構成

本テンプレートは、次のファイルとディレクトリで構成する。

<!-- 箇条書きの入れ子は、行頭を半角の空白2つずつ下げる。番号付きの箇条書きの中では3つずつ下げる -->

- 執筆者が編集するもの
  - 原稿の `b-thesis.md`
  - 参考文献を記述する `cite.yaml`
  - 図や画像を置く `assets/`
- 執筆者が編集しないもの
  - 設定を置く `config/`
    - 参照用のdocxを作るXML
    - 引用の書式を定めるCSL
    - Luaフィルター

原稿の記法と、変換後の表示の対応を[@tbl:syntax]に示す。執筆者は番号を書かない。番号は、変換するときに付く。

| 要素   | Markdownの記法              | docxでの表示                 |
| :----- | --------------------------- | ---------------------------- |
| 見出し | `#`、`##`、`###`            | 章、節、項の番号付きの見出し |
| 図     | `![キャプション](ファイル)` | 番号付きのキャプションと図   |
| 引用   | `[@id]`                     | 参考文献の番号               |

: Markdownの記法とdocxでの表示 {#tbl:syntax}

# 実装

## 変換の流れ

Pandocは、原稿を次の順に処理してdocxを出力する。

1. pandoc-crossrefで、図、表、数式、コードに番号を付け、相互参照を番号に置き換える
2. citeprocで、`cite.yaml` の文献とIEEEのCSLから、引用と参考文献の一覧を作る
3. Luaフィルターで、表紙、目次、見出しの番号、改ページ、表の書式、図の横並び、和文の著者名の区切りを処理する
4. 参照用のdocxのスタイルを使って、docxを出力する
5. 出力したdocxの、箇条書きの書式、数式のフォント、数式とコードの前後の配置を書き換える

## Luaフィルター

### 表の書式

<!-- コードは、ラベルを {#lst:ラベル} で付け、[@lst:ラベル] で参照する -->

Luaフィルターは、Pandocが読み込んだ文書の要素を、要素の種類ごとの関数で書き換える。[@lst:table-filter]は、表の列名を中央揃えにするフィルターである。

```{#lst:table-filter .lua caption="表の列名を中央揃えにするLuaフィルター"}
function Table(tbl)
  for _, row in ipairs(tbl.head.rows) do
    for _, cell in ipairs(row.cells) do
      cell.alignment = 'AlignCenter'
    end
  end
  return tbl
end
```

### 和文の著者名

IEEEの形式では、最後の著者名の前に「and」を入れる。和文の論文[@arakane2005]では、Luaフィルターが「and」をコンマに変える。

### 図の横並び

<!-- 横に並べる図は、::: side-by-side と ::: で囲み、空行で区切る。width の合計は100%以下にする -->

横に並べる図は、罫線のない1行の表に入れ、下端をそろえる。[@fig:side-left]と[@fig:side-right]は2枚を並べた例、[@fig:side3-left]、[@fig:side3-center]、[@fig:side3-right]は3枚を並べた例である。

::: side-by-side
![2枚の例（左）](assets/300_100.png){#fig:side-left width=45%}

![2枚の例（右）](assets/300_100.png){#fig:side-right width=45%}
:::

::: side-by-side
![3枚の例（左）](assets/300_100.png){#fig:side3-left width=30%}

![3枚の例（中央）](assets/300_100.png){#fig:side3-center width=30%}

![3枚の例（右）](assets/300_100.png){#fig:side3-right width=30%}
:::

## 版面の設計

版面は、A4縦の用紙に、40字×36行で本文を配置する。余白は、上を35mm、下、左、右を30mmとした。

<!-- 数式はLaTeXの記法で書く。別の行に置く数式は、ラベルを {#eq:ラベル} で付け、[@eq:ラベル] で参照する -->

1行の字数 $n$ は、[@eq:characters]で求められる。

$$
n = \frac{W - l - r}{s + d}
$$ {#eq:characters}

ここで、$W$ は用紙の幅、$l$ と $r$ は左右の余白、$s$ は文字の大きさ、$d$ は字間に加える空きである。文字の大きさは10.5ptである[^1]。空きを約0.12ptにすると、$n$ は40になる。

[^1]: 1ptは1/72インチで、約0.353mmである。

1ページの行数 $m$ は、[@eq:lines]で求められる。

$$
m = \left\lfloor \frac{H - t - b}{p} \right\rfloor
$$ {#eq:lines}

ここで、$H$ は用紙の高さ、$t$ と $b$ は上下の余白、$p$ は行送りである。行送りを18ptにすると、$m$ は36になる。

# 評価

本論文を本テンプレートで変換し、出力したdocxをWordで開いて、次の項目を確認した。

- 表紙の題目、所属、氏名に、参照用のdocxのスタイルが適用される
- 章、節、項に番号が付く
- 図、表、数式、コードに番号が付き、本文の相互参照が番号に置き換わる
- 引用が番号になり、参考文献の一覧が引用順に並ぶ
- 和文の著者名がコンマで区切られる
- 本文の1行が40字、1ページが36行になる

目次のページ番号は、Wordでフィールドを更新するまで表示されない。

この評価は、1つの論文の変換結果を対象とする。執筆にかかる時間や、執筆者にとっての使いやすさは評価していない。

# 結論

## まとめ

本論文では、Markdownで本文を書き、卒業論文の書式に合わせたdocxを出力するテンプレートを作成した。本論文を変換し、見出しと図表の番号、相互参照、参考文献の一覧が生成されることを確認した。

## 今後の課題

今後の課題は、複数の執筆者による利用の評価と、Zoteroなどの文献管理ソフトとの連携である。

# 謝辞 {.unnumbered}

本テンプレートは、Pandoc、pandoc-crossrefなどのオープンソースソフトウェアを使っている。これらの開発者に感謝する。

# 参考文献 {.unnumbered}

::: {#refs}
:::

<!-- 付録は、参考文献の後ろに書く。付録がないときは、この章を書かない -->

# 付録 {.unnumbered}

## 変換に使うコマンド

本論文は、次のコマンドでdocxに変換した。

```bash
make TIMESTAMP=false INPUT=b-thesis-samples.md
```
