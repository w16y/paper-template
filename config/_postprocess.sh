#!/bin/sh
# 変換したdocxを書き換える（Pandocの出力が固定の箇所）
# 箇条書き: インデントと行頭記号を変える
#   行頭記号: 記号は左から1字、本文は2字。番号付き: 番号は左から1字、本文は2.5字。1字は10.5pt（210）
# 数式: フォントをSTIX Two Mathにする（指定がないと、WordはCambria Mathで表示する）
# 数式: 直前の段落に、次の段落と同じページに置く指定（w:keepNext）を入れる
# コード: キャプションのあるコードブロックの段落前を0にする
# 章の見出し: nopagebreak クラスのある見出しの、段落前の改ページを外す
# どれも参照docxとフィルターでは指定できない
#   箇条書き: Pandocは番号の定義を自分で作り、参照docxの定義を使わない
#   数式のフォント: Pandocは参照docxのsettings.xmlから数式の設定（m:mathPr）を捨てる
#   数式の直前の段落、コードブロックの段落前、章の見出しの改ページ: Pandocは、段落のスタイルを変えずに指定を足す方法を持たない
# 使い方: sh config/_postprocess.sh output/file.docx
set -e
docx=$(realpath "$1")
work=$(mktemp -d)
cd "$work"
unzip -q "$docx" word/numbering.xml word/document.xml word/settings.xml
perl -0pi -e '
  s{<w:lvl w:ilvl="(\d)">((?:(?!</w:lvl>).)*?)<w:ind w:left="\d+" w:hanging="360" />}{
    my ($level, $body) = ($1, $2);
    my $hanging = $body =~ /w:numFmt w:val="bullet"/ ? 210 : 315;
    my $left = 210 + $hanging * ($level + 1);
    qq{<w:lvl w:ilvl="$level">$body<w:ind w:left="$left" w:hanging="$hanging" />};
  }gse;
  # 行頭記号を、どのレベルも本文のフォントの「•」（U+2022）にする。Pandocは、レベルごとに別のフォントの記号を出力する
  s{<w:lvlText w:val="[^"]+" />((?:(?!</w:lvl>).)*?)<w:rPr><w:rFonts w:ascii="(?:Symbol|Courier New|Wingdings)"[^>]*/></w:rPr>}{<w:lvlText w:val="\xE2\x80\xA2" />$1}gs' word/numbering.xml
# 数式のフォント: 文書の既定（settings.xml）と、数式の文字ごとの指定（Wordが数式を保存するときの形式）
perl -pi -e 's{<w:themeFontLang}{<m:mathPr><m:mathFont m:val="STIX Two Math" /></m:mathPr><w:themeFontLang}' word/settings.xml
perl -pi -e 's{(<m:t[ >])}{<w:rPr><w:rFonts w:ascii="STIX Two Math" w:hAnsi="STIX Two Math" /></w:rPr>$1}g' word/document.xml
# 章の見出し: _pagebreak.lua が入れた目印のある見出しの改ページを外し、目印を消す（目印は目次の行にも写る）
# 「10」は、参照docxでの heading 1 のスタイルID
perl -0pi -e '
  s{(<w:p><w:pPr><w:pStyle w:val="10" />)(</w:pPr>(?:(?!</w:p>).)*?<!--nopagebreak-->)}{$1<w:pageBreakBefore w:val="0"/>$2}gs;
  s{<!--nopagebreak-->}{}g' word/document.xml
# 数式の直前の段落: _math.lua が数式の前に入れた空きの段落（w:keepNext のある空の段落）を目印にする
# 直前が別の数式の後ろの空きのときは、その数式にも指定を入れ、数式どうしを同じページに置く
# コードブロックの段落前: 直前の段落がキャプション（Table Caption）のコードブロックを対象にする
perl -0pi -e '
  my $spacer = qr{^<w:p><w:pPr><w:keepNext/><w:snapToGrid };
  sub keep {
    return if $_[0] =~ m{^<w:p><w:pPr>(?:<w:pStyle [^>]*/>)?<w:keepNext};
    $_[0] =~ s{^<w:p><w:pPr>(<w:pStyle [^>]*/>)?}{<w:p><w:pPr>$1<w:keepNext/>}
      or $_[0] =~ s{^<w:p>}{<w:p><w:pPr><w:keepNext/></w:pPr>};
  }
  my @paragraphs = split /(?=<w:p>)/;
  for my $i (2 .. $#paragraphs) {
    if ($paragraphs[$i - 1] =~ m{^<w:p><w:pPr><w:pStyle w:val="TableCaption" />}) {
      $paragraphs[$i] =~ s{^(<w:p><w:pPr><w:pStyle w:val="SourceCode0" />)}{$1<w:spacing w:before="0"/>};
    }
    next unless $paragraphs[$i] =~ $spacer;
    my $after_math = $paragraphs[$i - 1] =~ m{^<w:p><w:pPr><w:snapToGrid } && $paragraphs[$i - 2] =~ m{^<w:p><w:pPr><w:pStyle w:val="DisplayMath"};
    keep($paragraphs[$i - 1]);
    keep($paragraphs[$i - 2]) if $after_math;
  }
  $_ = join "", @paragraphs' word/document.xml
zip -q "$docx" word/numbering.xml word/document.xml word/settings.xml
rm -r "$work"
