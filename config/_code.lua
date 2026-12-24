-- 番号付きのコードのキャプションに、参照docxの段落スタイル「Table Caption」を適用するフィルター
-- pandoc-crossrefは、番号付きのコードを listing クラスのDivで包み、先頭にキャプションのDivを入れる
-- キャプションのDivには、段落スタイル「Caption」が指定されている
function Div(div)
  if not div.classes:includes('listing') then
    return nil
  end
  div.content[1].attributes['custom-style'] = 'Table Caption'
  return div
end
