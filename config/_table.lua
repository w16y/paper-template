-- 表の列名を中央揃えにし、表内の <br> をWordの改行に変換するフィルター
-- 表の後ろに、高さを固定した空の段落で半行の空きを入れる。キャプションのない表は、前にも入れる
-- （キャプションのある表の前の空きは、段落スタイル「Table Caption」の段落前が作る）
local SPACE = 180 -- 半行（9pt）。単位は1/20pt

function Table(tbl)
  for _, row in ipairs(tbl.head.rows) do
    for _, cell in ipairs(row.cells) do
      cell.alignment = 'AlignCenter'
    end
  end

  tbl = tbl:walk({
    RawInline = function(el)
      if el.format == 'html' and el.text:match('^<br%s*/?>$') then
        return pandoc.LineBreak()
      end
    end
  })

  if FORMAT ~= 'docx' then
    return tbl
  end
  local spacer = pandoc.RawBlock('openxml', string.format(
    '<w:p><w:pPr><w:snapToGrid w:val="0"/><w:spacing w:before="0" w:after="0" w:line="%d" w:lineRule="exact"/></w:pPr></w:p>',
    SPACE))
  if #tbl.caption.long == 0 then
    return { spacer, tbl, spacer }
  end
  return { tbl, spacer }
end
