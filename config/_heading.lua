-- 見出しに番号を付けるフィルター。番号と題の間は全角スペースにする
-- 章（第1レベル）の番号は「第1章」、節と項の番号は「1.1」「1.1.1」の形式にする
-- 番号は、Pandocの --number-sections と同じ関数で振る。unnumbered クラスの見出しと、unnumbered クラスの章の中の節と項には付けない
-- （--number-sections は番号の後ろにタブを出力し、空きが見出しのレベルと番号の桁数で変わるので、使わない）
local SEPARATOR = '　'

function Pandoc(doc)
  -- 番号を振った複製から、見出しの識別子ごとの番号を得る。複製では、識別子と番号は見出しを包むDivにある
  local numbers = {}
  pandoc.utils.make_sections(true, nil, doc.blocks):walk({
    Div = function(section)
      numbers[section.identifier] = section.attributes.number
    end,
  })

  local in_numbered_chapter = true
  doc.blocks = doc.blocks:walk({
    Header = function(header)
      if header.level == 1 then
        in_numbered_chapter = not header.classes:includes('unnumbered')
      end
      local number = numbers[header.identifier]
      if not (number and in_numbered_chapter) then
        return nil
      end
      if header.level == 1 then
        number = '第' .. number .. '章'
      end
      local span = pandoc.Span(pandoc.Str(number), pandoc.Attr('', {}, { ['custom-style'] = 'Section Number' }))
      header.content = pandoc.Inlines({ span, pandoc.Str(SEPARATOR) }) .. header.content
      return header
    end,
  })
  return doc
end
