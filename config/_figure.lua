-- ::: side-by-side で囲んだ図を表に横並びで配置するフィルター
-- 各図の番号とキャプションはpandoc-crossrefが付けたものをそのまま使う
-- 表には参照docxの表スタイル「FigureTable」（罫線なし・中央揃え・下寄せ）を適用する
-- 列幅は指定せず、表の幅を画像に合わせて自動調整する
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
