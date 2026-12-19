# 学術論文執筆テンプレート

MarkdownとPandocを使用した学術論文執筆のためのテンプレート。

## 特徴

- Markdownで論文を執筆
- PandocによるWord文書出力
- 参考文献管理（YAML形式）
- Dockerによる環境依存なしのビルド

## ディレクトリ構造

```
.
├── b-thesis-template.md  # 卒論テンプレート
├── kiyou-template.md     # 紀要テンプレート
├── cite.yaml             # 参考文献
├── Makefile              # ビルド自動化
├── config/               # Pandoc設定ファイル
│   ├── _b-thesis-template.docx       # 卒論Word出力テンプレート
│   ├── _hinagata-horizontal-ja.docx  # 紀要Word出力テンプレート
│   ├── _ieee.csl         # IEEE引用スタイル
│   ├── _output.yaml      # 出力設定
│   ├── _figure.lua       # 図の横並びフィルター
│   ├── _pagebreak.lua    # ページ区切りフィルター
│   ├── _refs.lua         # 参考文献フィルター
│   ├── _table.lua        # 表の書式フィルター
│   └── _toc-inject.lua   # 目次挿入フィルター
├── output/               # 出力ディレクトリ
└── assets/               # 画像等のリソース
```

## 使い方

### 1. 新しい論文の作成

1. `b-thesis-template.md`をベースに執筆
2. 先頭の `:::` ブロック（題目、所属、氏名等）を編集
3. 各セクションに内容を記入

### 2. 論文のビルド（Docker使用）

```bash
# デフォルト（b-thesis-template.md）をビルド
make

# 特定のファイルをビルド
make INPUT=your_paper.md

# 紀要をビルド
make INPUT=kiyou-template.md REFERENCE_DOC=config/_hinagata-horizontal-ja.docx

# タイムスタンプなしでビルド（上書き）
make TIMESTAMP=false INPUT=your_paper.md

# 出力ディレクトリをクリーン
make clean

# ヘルプを表示
make help
```

### VSCodeでプレビュー

推奨拡張の [Office Preview](https://marketplace.visualstudio.com/items?itemName=zero3.office-preview)（`zero3.office-preview`）を入れると、`output/` のDOCXをVSCode内で表示できる。

1. `output/` のDOCXをクリックして開く（初回のみ描画エンジンibisOfficeを約44MBダウンロードする）
2. `make TIMESTAMP=false INPUT=your_paper.md` で再ビルドすると、表示が自動で更新される（タイムスタンプ付きのビルドは別ファイルになるため更新されない）

> **注意**: プレビューはWordとは別の描画エンジンによるもの。体裁の最終確認はWordで行う。

### 3. 参考文献の管理

`cite.yaml`に参考文献を追加：

```yaml
# 英語著者名: family/given を使用（イニシャルに自動変換される）
- id: smith2024
  type: article-journal
  author:
    - family: Smith
      given: John
  title: "Paper Title"
  container-title: Journal Name
  volume: 1
  page: 1-10
  issued:
    year: 2024

# 日本語著者名: literal を使用（フルネームがそのまま出力される）
- id: yamada2024
  type: article-journal
  author:
    - literal: 山田太郎
  title: "論文タイトル"
  container-title: 情報処理学会論文誌
  volume: 1
  page: 1-10
  issued:
    year: 2024
```

> **注意**: 日本語の著者名には `literal` フィールドを使用する。`family`/`given` を使うと名前がイニシャルに省略されピリオドが付く。

本文中での引用：
```markdown
既存研究では[@smith2024]...
複数の文献[@smith2024; @yamada2024]では...
```

## 必要な環境

- Docker Desktop または Docker Engine
- Make（makeコマンド）
