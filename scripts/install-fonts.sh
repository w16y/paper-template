#!/bin/sh
# 卒論のdocxで使うNotoフォントを、配布元からダウンロードしてインストールする（Mac用）
# コンテナの起動時にPC側で実行される（.devcontainer/devcontainer.json の initializeCommand）
# 数式のSTIX Two MathはmacOSに標準で入っているので、インストールしない
# Mac以外では何もしない。インストール済みのファイルはダウンロードしない
set -e
[ "$(uname)" = Darwin ] || exit 0
base=https://github.com/notofonts/noto-cjk/raw/main
dest="$HOME/Library/Fonts"
mkdir -p "$dest"
for file in \
  Serif/SubsetOTF/JP/NotoSerifJP-Regular.otf \
  Serif/SubsetOTF/JP/NotoSerifJP-Bold.otf \
  Sans/SubsetOTF/JP/NotoSansJP-Regular.otf \
  Sans/SubsetOTF/JP/NotoSansJP-Bold.otf \
  Sans/Mono/NotoSansMonoCJKjp-Regular.otf \
  Sans/Mono/NotoSansMonoCJKjp-Bold.otf
do
  name=$(basename "$file")
  [ -e "$dest/$name" ] && continue
  echo "フォントをインストール: $name"
  curl -fsSL -o "$dest/$name.part" "$base/$file"
  mv "$dest/$name.part" "$dest/$name"
done
