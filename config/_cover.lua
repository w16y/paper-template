-- YAMLフロントマターの項目から表紙を作るフィルター
-- 項目ごとに、参照docxの段落スタイルを適用した段落を、下の順で本文の先頭に入れる
-- 値を複数行にするには、`|` に続けて書き、行末に `\` を付ける
-- 学籍番号は必須で、「学籍番号 0103099」の形式で出力する。番号は、入力のファイルの student-id の行から文字のまま読む
-- （YAMLは数字だけの値を数値として読むので、メタデータの値では先頭の0が落ちる）
-- 表紙はこのフィルターが作るので、Pandocが題目と著者を出力しないテンプレート（_template.openxml）を使う
local FIELDS = {
  { 'document-type', 'Document Type' },
  { 'title', 'Title' },
  { 'subtitle', 'Subtitle' },
  { 'affiliation', 'Affiliation' },
  { 'student-id', 'Student ID' },
  { 'author', 'Author' },
}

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
  doc.blocks = cover .. doc.blocks
  return doc
end
