-- 本文の書き間違いを見つけて、変換をエラーで止めるフィルター
-- 参照: pandoc-crossrefは未定義の参照を太字の「¿fig:ラベル?」に、citeprocは未定義の文献を引用の中の太字の「id?」に置き換え、変換は続ける
-- 脚注: Pandocは、内容のない脚注の [^1] を文字のまま出力する
-- ラベル: pandoc-crossrefは、ラベルのない図、表、コードに番号を付けない。ラベルのないコードは、キャプションも出力されない
function Pandoc(doc)
  local errors, seen = {}, {}
  local function add(message)
    if not seen[message] then
      seen[message] = true
      table.insert(errors, '  ' .. message)
    end
  end
  local function add_reference(key)
    add('[@' .. key .. '] の参照先がありません。ラベルか、cite.yaml の id を確認してください。')
  end
  local function check_label(prefix, id, caption)
    if caption ~= '' and id:sub(1, #prefix) ~= prefix then
      add('キャプション「' .. caption .. '」にラベルがありません。{#' .. prefix .. 'ラベル} を付けてください。')
    end
  end

  doc:walk({
    Strong = function(strong)
      local label = pandoc.utils.stringify(strong):match('^¿(%a+:.+)%?$')
      if label then
        add_reference(label)
      end
    end,
    Cite = function(cite)
      cite.content:walk({
        Strong = function(strong)
          local text = pandoc.utils.stringify(strong)
          for _, citation in ipairs(cite.citations) do
            if text == citation.id .. '?' then
              add_reference(citation.id)
            end
          end
        end,
      })
    end,
    Str = function(str)
      for note in str.text:gmatch('%[%^[^%]]+%]') do
        add(note .. ' の脚注の内容がありません。「' .. note .. ': 内容」の行を書いてください。')
      end
    end,
    Figure = function(figure)
      check_label('fig:', figure.identifier, pandoc.utils.stringify(figure.caption.long))
    end,
    Table = function(tbl)
      check_label('tbl:', tbl.identifier, pandoc.utils.stringify(tbl.caption.long))
    end,
    CodeBlock = function(code)
      check_label('lst:', code.identifier, code.attributes.caption or '')
    end,
  })

  if #errors > 0 then
    error('本文に次の誤りがあります。\n' .. table.concat(errors, '\n'), 0)
  end
end
