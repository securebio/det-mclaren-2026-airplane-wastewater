-- Resolve cross-references to figures, tables and sections that are in the
-- other submission document (main.qmd and supplement.qmd).
--
-- Quarto resolves `@fig-x` and `[text](#sec-x)` only when the target is in
-- the document being rendered. This filter handles the targets that are not:
-- It reads the other document's label table, named by the `external-labels`
-- metadata field, and replaces
--
--   `@fig-x` or `@tbl-x`   with the table's text for the label ("Figure S1"),
--   `[text](#sec-x)`       with `text`, without the link.
--
-- The label table has one line per label: the label, a tab, and the text to
-- substitute (empty for a section). render-submission.sh writes the tables
-- from the LaTeX .aux files, so the numbers are the ones LaTeX assigned.
--
-- List the filter under `filters` without an `at:` stage. It then runs
-- before Quarto resolves cross-references but after Quarto has parsed the
-- captions given as chunk options. With `at: pre-ast`, a reference inside a
-- `tbl-cap` is still an unparsed string, and the filter misses it.

local labels = {}

local function read_labels(meta)
  if not meta["external-labels"] then
    return
  end
  local path = pandoc.utils.stringify(meta["external-labels"])
  local file = assert(io.open(path), "cannot open the label table " .. path)
  for line in file:lines() do
    local label, text = line:match("^([^\t]+)\t(.*)$")
    if label then
      labels[label] = text
    end
  end
  file:close()
end

local function replace_reference(cite)
  local text = labels[cite.citations[1].id]
  if #cite.citations == 1 and text and text ~= "" then
    -- A non-breaking space keeps "Figure" and its number on one line, as in
    -- Quarto's own cross-references.
    return pandoc.Str((text:gsub(" ", "\u{a0}")))
  end
end

local function unlink_section(link)
  local label = link.target:match("^#(.+)$")
  if label and labels[label] then
    return link.content
  end
end

return {
  { Meta = read_labels },
  { Cite = replace_reference, Link = unlink_section },
}
