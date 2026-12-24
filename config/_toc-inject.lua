-- _cover.lua が入れた [TOC] の段落を目次に置き換えるフィルター
-- 目次は、見出しごとに1行ずつ作る。行は、見出しの文字、タブ、ページ番号でできている
--   行の段落スタイルは、見出しのレベルごとに「toc 1」「toc 2」「toc 3」
--   章（第1レベル）の見出しの文字には、文字スタイル「TOC Chapter」を適用する
--   ページ番号は、見出しに付けたしおりを参照するフィールドで、Wordがフィールドを更新すると入る
-- 見出しの番号を含めるので、_heading.lua の後に実行する
-- メタデータ toc-depth は、目次に入れる見出しのレベルの上限（既定は3）
-- （WordのTOCフィールドは、見出しの文字とページ番号に別々の書式を付けられないので、使わない）
local BOOKMARK_ID_BASE = 100000 -- Pandocが振るしおりのidと重ならない値

local function raw(xml)
  return pandoc.RawInline('openxml', xml)
end

-- 見出しの文字から、文字スタイルの指定（番号の Section Number、インラインコードの Verbatim Char など）を外す
local function plain(inlines)
  return inlines:walk({
    Span = function(span)
      return span.content
    end,
    Code = function(code)
      return pandoc.Str(code.text)
    end,
  })
end

local function entry(header, name)
  local text = plain(header.content)
  if header.level == 1 then
    text = pandoc.Inlines({ pandoc.Span(text, pandoc.Attr('', {}, { ['custom-style'] = 'TOC Chapter' })) })
  end
  local inlines = pandoc.Inlines({ raw(string.format('<w:hyperlink w:anchor="%s" w:history="1">', name)) })
  inlines:extend(text)
  inlines:insert(raw(string.format(
    '<w:r><w:tab/></w:r><w:fldSimple w:instr=" PAGEREF %s \\h " w:dirty="true"><w:r><w:t></w:t></w:r></w:fldSimple></w:hyperlink>',
    name)))
  return pandoc.Div(pandoc.Para(inlines),
    pandoc.Attr('', {}, { ['custom-style'] = 'toc ' .. header.level }))
end

function Pandoc(doc)
  local depth = tonumber(pandoc.utils.stringify(doc.meta['toc-depth'] or '3'))

  -- 見出しにしおりを付け、目次の行を集める
  local toc = pandoc.Blocks({
    pandoc.Div(pandoc.Para('目次'), pandoc.Attr('', {}, { ['custom-style'] = 'TOC Heading' })),
  })
  local count = 0
  doc.blocks = doc.blocks:walk({
    Header = function(header)
      if header.level > depth then
        return nil
      end
      count = count + 1
      local name = string.format('_Toc%06d', count)
      toc:insert(entry(header, name))
      local id = BOOKMARK_ID_BASE + count
      header.content:insert(1, raw(string.format('<w:bookmarkStart w:id="%d" w:name="%s"/>', id, name)))
      header.content:insert(raw(string.format('<w:bookmarkEnd w:id="%d"/>', id)))
      return header
    end,
  })

  doc.blocks = doc.blocks:walk({
    Para = function(para)
      if pandoc.utils.stringify(para) == '[TOC]' then
        return toc
      end
    end,
  })
  return doc
end
