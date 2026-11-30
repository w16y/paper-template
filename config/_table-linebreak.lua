-- 表内の <br> をWordの改行に変換するフィルター
function Table(tbl)
  return tbl:walk({
    RawInline = function(el)
      if el.format == 'html' and el.text:match('^<br%s*/?>$') then
        return pandoc.LineBreak()
      end
    end
  })
end
