-- Write the main text's top-level sections the way the sample document of
-- ASM's LaTeX class (asmarticle.cls) does. In LaTeX output only:
--
--   The "Abstract" and "Importance" sections become the class's `abstract`
--   and `importance` environments, which print their own headings. As in
--   the sample, `importance` is nested at the end of `abstract`, and each
--   environment begins on the line of its first paragraph. With a blank line
--   between them, the class indents that paragraph and leaves a larger gap
--   below the heading.
--
--   The other first-level headings are put in capitals. The class does not
--   capitalize them; the sample types them that way.

if not quarto.doc.is_format("latex") then
  return {}
end

local function latex(text)
  return pandoc.RawBlock("latex", text)
end

local function capitalize(inlines)
  return inlines:walk({
    Str = function(str)
      return pandoc.Str(pandoc.text.upper(str.text))
    end,
  })
end

local function restructure(doc)
  local blocks = pandoc.List()
  -- The environments that are open, innermost last
  local open = pandoc.List()
  -- The environment to begin at the next block
  local starting = nil
  for _, block in ipairs(doc.blocks) do
    if starting then
      local begin = "\\begin{" .. starting .. "}"
      if block.t == "Para" then
        block.content:insert(1, pandoc.RawInline("latex", begin .. "%\n"))
      else
        blocks:insert(latex(begin))
      end
      starting = nil
    end
    if block.t == "Header" and block.level == 1 then
      if block.identifier == "abstract" then
        starting = "abstract"
        open:insert(starting)
      elseif block.identifier == "importance" and open[#open] == "abstract" then
        starting = "importance"
        open:insert(starting)
      else
        while #open > 0 do
          blocks:insert(latex("\\end{" .. open:remove() .. "}"))
        end
        block.content = capitalize(block.content)
        blocks:insert(block)
      end
    else
      blocks:insert(block)
    end
  end
  doc.blocks = blocks
  return doc
end

return { { Pandoc = restructure } }
