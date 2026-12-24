-- ::: side-by-side で囲んだ図を表に横並びで配置するフィルター
-- 各図の番号とキャプションはpandoc-crossrefが付けたものをそのまま使う
-- 表には参照docxの表スタイル「FigureTable」（罫線なし・中央揃え・下寄せ）を適用する
-- 列幅は指定せず、表の幅を画像に合わせて自動調整する
-- 表が続くときは、間に高さ0.7ptの空の段落を入れる。行と行の間は、キャプションの段落後と図の段落前の合計になる
-- （Wordは、間に段落のない表を1つの表にする。Pandocは、続く表の間に1行の高さの段落を入れる。0.7ptは、Wordが指定できる行の高さの下限）
local SEPARATOR = pandoc.RawBlock('openxml',
  '<w:p><w:pPr><w:snapToGrid w:val="0"/><w:spacing w:before="0" w:after="0" w:line="14" w:lineRule="exact"/></w:pPr></w:p>')

function Div(div)
  if not div.classes:includes('side-by-side') then
    return nil
  end

  local cells, colspecs = {}, {}
  for _, block in ipairs(div.content) do
    table.insert(cells, pandoc.Cell({ block }))
    table.insert(colspecs, { pandoc.AlignCenter, pandoc.ColWidthDefault })
  end

  local body = { attr = pandoc.Attr(), head = {}, body = { pandoc.Row(cells) }, row_head_columns = 0 }
  return pandoc.Table(pandoc.Caption(), colspecs, pandoc.TableHead(), { body }, pandoc.TableFoot(),
    pandoc.Attr('', {}, { ['custom-style'] = 'FigureTable' }))
end

function Blocks(blocks)
  if FORMAT ~= 'docx' then
    return nil
  end
  local result = pandoc.Blocks({})
  for _, block in ipairs(blocks) do
    local last = result[#result]
    if block.t == 'Table' and last and last.t == 'Table' then
      result:insert(SEPARATOR)
    end
    result:insert(block)
  end
  return result
end
