-- 参考文献で、和文の著者名の間の and をコンマに変換するフィルター
local function is_japanese(el)
  return el.t == 'Str' and utf8.codepoint(el.text) >= 0x3040
end

function Span(span)
  if not span.classes:includes('csl-right-inline') then
    return nil
  end

  -- 削除で添字がずれないよう、末尾から走査
  local c = span.content
  for i = #c - 2, 3, -1 do
    if c[i].text == 'and' and is_japanese(c[i - 2]) and is_japanese(c[i + 2]) then
      c[i - 2].text = c[i - 2].text:gsub(',?$', ',', 1)
      c:remove(i + 1)
      c:remove(i)
    end
  end
  return span
end
