-- ディスプレイ数式の段落に、参照docxの段落スタイル「Display Math」を適用し、前後に半行の空きを入れるフィルター
-- 文の途中に書いたディスプレイ数式は、前後の文と別の段落にする
-- 「Display Math」は行間を1行にする（本文の行間の倍率0.917では、分数の下が欠ける）
-- 番号付きの数式は、pandoc-crossrefがラベルのSpanで包んでいる
-- Divのmathクラスは、直後の段落を数式の後と同じ「First Paragraph」にする
-- 数式を直前の段落と同じページに置くために、前の空きの段落に、次の段落と同じページに置く指定（w:keepNext）を入れる
-- 直前の段落には、_postprocess.sh が同じ指定を入れる（Pandocは、スタイルを変えずに段落へ指定を足せない）
-- 空きは、高さを固定した空の段落で入れる
-- （Wordは、数式の段落の「段落前」の間隔だけ数式を余分に下げるので、スタイルの間隔では空けない）
local SPACE = 180 -- 半行（9pt）。単位は1/20pt

local function is_display_math(inline)
  if inline.t == 'Span' and #inline.content == 1 then
    inline = inline.content[1]
  end
  return inline.t == 'Math' and inline.mathtype == 'DisplayMath'
end

local function spacer(keep_next)
  return pandoc.RawBlock('openxml', string.format(
    '<w:p><w:pPr>%s<w:snapToGrid w:val="0"/><w:spacing w:before="0" w:after="0" w:line="%d" w:lineRule="exact"/></w:pPr></w:p>',
    keep_next and '<w:keepNext/>' or '', SPACE))
end

local function is_space(inline)
  return inline and (inline.t == 'Space' or inline.t == 'SoftBreak')
end

-- 段落を、ディスプレイ数式の位置で分ける。数式は、それだけの段落にする
function Para(para)
  local blocks, text = pandoc.Blocks({}), pandoc.Inlines({})
  local function flush()
    while is_space(text[1]) do
      text:remove(1)
    end
    while is_space(text[#text]) do
      text:remove()
    end
    if #text > 0 then
      blocks:insert(pandoc.Para(text))
      text = pandoc.Inlines({})
    end
  end

  local found = false
  for _, inline in ipairs(para.content) do
    if is_display_math(inline) then
      found = true
      flush()
      local math = pandoc.Div(pandoc.Para({ inline }), pandoc.Attr('', { 'math' }, { ['custom-style'] = 'Display Math' }))
      if FORMAT == 'docx' then
        blocks:extend({ spacer(true), math, spacer(false) })
      else
        blocks:insert(math)
      end
    else
      text:insert(inline)
    end
  end
  if not found then
    return nil
  end
  flush()
  return blocks
end
