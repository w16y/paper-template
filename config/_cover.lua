-- YAMLフロントマターの項目から表紙を作り、本文の前に、表紙、目次の順に入れるフィルター
-- 項目ごとに、参照docxの段落スタイルを適用した段落を、下の順で本文の先頭に入れる
-- 値を複数行にするには、`|` に続けて書き、行末に `\` を付ける
-- 学籍番号は必須で、「学籍番号 0103099」の形式で出力する。番号は、入力のファイルの student-id の行から文字のまま読む
-- （YAMLは数字だけの値を数値として読むので、メタデータの値では先頭の0が落ちる）
-- 表紙と目次の後ろに、セクション区切りを入れる。[TOC] の段落は、_toc-inject.lua が目次に置き換える
-- 表紙はこのフィルターが作るので、Pandocが題目と著者を出力しないテンプレート（_template.openxml）を使う
local FIELDS = {
  { 'document-type', 'Document Type' },
  { 'title', 'Title' },
  { 'subtitle', 'Subtitle' },
  { 'affiliation', 'Affiliation' },
  { 'student-id', 'Student ID' },
  { 'author', 'Author' },
}

-- 次のページから始まるセクション区切り。用紙、余白、文字数と行数は参照docxと同じで、フッターはない
local SECTION_BREAK = pandoc.RawBlock('openxml',
  '<w:p><w:pPr><w:sectPr>' ..
  '<w:type w:val="nextPage"/>' ..
  '<w:pgSz w:w="11906" w:h="16838"/>' ..
  '<w:pgMar w:top="1985" w:right="1701" w:bottom="1701" w:left="1701" w:header="720" w:footer="720" w:gutter="0"/>' ..
  '<w:docGrid w:type="linesAndChars" w:linePitch="360" w:charSpace="506"/>' ..
  '</w:sectPr></w:pPr></w:p>')

local function inlines(value)
  if pandoc.utils.type(value) == 'Blocks' then
    return pandoc.utils.blocks_to_inlines(value, { pandoc.LineBreak() })
  end
  return pandoc.Inlines(value)
end

local function student_id()
  local source = io.open(PANDOC_STATE.input_files[1]):read('a')
  local number = source:match('\nstudent%-id:%s*["\']?([^"\'#\n]-)["\']?%s*[#\n]')
  if not number or number == '' then
    error('フロントマターに学籍番号がありません。「student-id: 0103099」のように、1行で書いてください。', 0)
  end
  return '学籍番号 ' .. number
end

function Pandoc(doc)
  doc.meta['student-id'] = student_id()
  local cover = pandoc.Blocks({})
  for _, field in ipairs(FIELDS) do
    local key, style = field[1], field[2]
    if doc.meta[key] then
      cover:insert(pandoc.Div(pandoc.Para(inlines(doc.meta[key])), pandoc.Attr('', {}, { ['custom-style'] = style })))
    end
  end
  cover:extend({ SECTION_BREAK, pandoc.Para('[TOC]'), SECTION_BREAK })
  doc.blocks = cover .. doc.blocks
  return doc
end
