# 卒業論文テンプレート

Markdownで書いた原稿を、Pandocで卒業論文のdocxに変換するテンプレート。

1. [準備](#1-準備): 自分のリポジトリを作成し、VS Codeで開く
2. [執筆](#2-執筆): 原稿を編集し、docxに変換して確認し、GitHubに保存する
3. [添削](#3-添削): docxを担当教員に提出し、コメントをもとに原稿を修正する
4. [提出](#4-提出): 提出用のdocxとpdfを作成する

| ファイル | 内容 |
| --- | --- |
| `b-thesis.md` | 論文の原稿 |
| `b-thesis-samples.md` | 見本の論文 |
| `cite.yaml` | 論文の参考文献 |
| `cite-samples.yaml` | 見本の参考文献 |
| `assets/` | 図や画像 |

執筆では、`b-thesis.md`、`cite.yaml`、`assets/` を編集する。

## 1. 準備

### 自分のリポジトリを作成する

原稿は、自分のGitHubアカウントの非公開リポジトリに保存する。

1. [GitHub](https://github.com/)のアカウントを作成し、サインイン
2. [w16y/paper-template](https://github.com/w16y/paper-template)の画面で「Use this template」→「Create a new repository」を選択
3. 「Owner」で自分のアカウントを選択し、リポジトリの名前を入力
4. 公開範囲で「Private」を選択し、リポジトリを作成
5. 作成したリポジトリの「Settings」→「Collaborators」→「Add people」で、担当教員のGitHubアカウントを招待

### アプリをインストールする

Macでは、次の順にインストールする。

1. [Docker Desktop](https://docs.docker.com/desktop/setup/install/mac-install/)
2. ターミナルで `xcode-select --install` を実行し、Gitをインストール
3. [VS Code](https://code.visualstudio.com/)
4. VS Codeの拡張「Dev Containers」

<details>
<summary>Windowsでインストールする手順</summary>

1. 管理者として開いたPowerShellで `wsl --install` を実行し、PCを再起動
2. [Docker Desktop](https://docs.docker.com/desktop/setup/install/windows-install/)
3. [Git](https://git-scm.com/downloads/win)
4. [VS Code](https://code.visualstudio.com/)
5. VS Codeの拡張「Dev Containers」

</details>

### VS Codeで開く

1. Docker Desktopを起動
2. VS Codeのコマンドパレットで「Git: Clone」を実行し、自分のリポジトリを選択
3. クローンしたフォルダーをVS Codeで開く
4. VS Codeのターミナルで、Gitに名前とメールアドレスを設定

   ```bash
   git config --local user.name "名前"
   git config --local user.email "GitHubに登録したメールアドレス"
   ```

5. コマンドパレットで「Dev Containers: Reopen in Container」を実行
6. 初回は、コンテナの起動後にWordとVS Codeを再起動し、フォントを反映

初回は、コンテナの作成に時間がかかる。2回目以降は、手順1、3、5を実行する。

<details>
<summary><h3>GitHub Codespacesで開く</h3></summary>

GitHub Codespacesでは、ブラウザで執筆する。

1. 自分のリポジトリの画面で「Code」→「Codespaces」→「Create codespace on main」を選択
2. docxをWordで開くPCに、フォントをインストール

   Macでは、ターミナルで次のコマンドを実行する。

   ```bash
   curl -fsSL https://raw.githubusercontent.com/w16y/paper-template/main/scripts/install-fonts.sh | sh
   ```

   <details>
   <summary>Windowsでインストールする手順</summary>

   PowerShellで次のコマンドを実行する。

   ```powershell
   irm https://raw.githubusercontent.com/w16y/paper-template/main/scripts/install-fonts.ps1 | iex
   ```

   </details>

GitHubの個人アカウントでは、毎月の利用枠まで無料で使用できる。codespaceは、一定の期間使用しないと削除されるため、原稿を[GitHubに保存する](#githubに保存する)。

</details>

## 2. 執筆

### 原稿を編集する

1. `b-thesis.md` の先頭の項目に、題目、学籍番号、氏名などを記入
2. 見出しの下に本文を記入
3. 引用する文献を `cite.yaml` に追加

書き方は、`b-thesis-samples.md` の本文とコメントに記載している。詳細は、公式ドキュメントの[Pandoc User's Guide](https://pandoc.org/MANUAL.html#pandocs-markdown)と[pandoc-crossref](https://lierdakil.github.io/pandoc-crossref/)を参照する。

### docxに変換して確認する

Macでは <kbd>Cmd</kbd>+<kbd>Shift</kbd>+<kbd>B</kbd>、Windowsでは <kbd>Ctrl</kbd>+<kbd>Shift</kbd>+<kbd>B</kbd> を押す。メニューの「ターミナル」→「ビルド タスクの実行...」でも変換できる。

原稿と見本のdocxが `output/` に保存され、VS Codeに原稿のプレビューが表示される。

原稿の記法に誤りが見つかると、変換が停止し、原因がターミナルに表示される。原因をもとに原稿を修正し、もう一度変換する。

Wordで確認する場合は、VS Codeのエクスプローラーでdocxを右クリックし、「既定のアプリで開く」を選択する。GitHub Codespacesでは、「ダウンロード...」でPCに保存し、Wordで開く。

### GitHubに保存する

原稿をGitHubに保存する。

1. VS Codeの左端のアイコンから「ソース管理」を開く
2. 変更の内容を簡潔に入力し、「コミット」を選択
3. 「変更の同期」を選択

`output/` のdocxとpdfは、GitHubに保存されない。

## 3. 添削

1. 「ターミナル」→「タスクの実行...」→「提出用ビルド(docx)」を選択
2. `output/` に保存された、ファイル名に日時を含むdocxを担当教員に提出
3. 担当教員がWordでコメントを追加したdocxを受領
4. コメントをもとに `b-thesis.md` を修正
5. docxに変換して確認し、GitHubに保存

docxは直接編集しない。docxの変更は、`b-thesis.md` に反映されない。

## 4. 提出

Macでは、次の手順でdocxとpdfを同時に作成する。

1. フォルダーを、Dev Containerを使わずにVS Codeで開く
2. 「ターミナル」→「タスクの実行...」→「提出用ビルド(docx + pdf)」を選択
3. 初回は、VS CodeによるWordの制御を許可

Dev Containerの中ではWordを操作できないため、このタスクは使用できない。

<details>
<summary>WindowsとGitHub Codespacesでpdfを作成する手順</summary>

1. 「ターミナル」→「タスクの実行...」→「提出用ビルド(docx)」を選択
2. 出力したdocxをWordで開く
3. 「ファイル」→「名前を付けて保存」で、pdfを選択して保存

</details>

提出前に、pdfで次の項目を確認する。

- 目次のページ番号
- 図表の位置
- 改ページ

## ターミナルでの変換

`make` を実行すると、docxを `output/` に保存する。Dev Containerの外で実行する場合は、Dockerを起動しておく。

```bash
make                                            # 原稿を、ファイル名に日時を付けたdocxに変換
make TIMESTAMP=false                            # 原稿をdocxに変換し、前回のdocxを上書き
make TIMESTAMP=false INPUT=b-thesis-samples.md  # 見本をdocxに変換
make pdf                                        # Macで、原稿をdocxとpdfに変換
make clean                                      # output/ の中身を削除
```

## テンプレートの更新

テンプレートの変更は、作成済みのリポジトリに反映されない。修正が必要な場合は、担当教員が差し替えるファイルを連絡する。

テンプレートを変更した場合は、`make test` で、docxが[書式仕様](docs/thesis-format-spec.md)に適合することを確認する。このテストは、`b-thesis-samples.md` を変換したdocxを対象とする。
