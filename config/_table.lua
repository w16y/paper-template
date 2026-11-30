-- 表の列名を中央揃えにし、表内の <br> をWordの改行に変換するフィルター
function Table(tbl)
  for _, row in ipairs(tbl.head.rows) do
    for _, cell in ipairs(row.cells) do
      cell.alignment = 'AlignCenter'
    end
  end

  return tbl:walk({
    RawInline = function(el)
      if el.format == 'html' and el.text:match('^<br%s*/?>$') then
        return pandoc.LineBreak()
      end
    end
  })
end
