#!/usr/bin/env bash
# Render the two documents submitted to the journal: main.qmd (the TeX file
# main.tex and main.pdf) and supplement.qmd (supplement.pdf).
#
# Each document refers to figures, tables and sections of the other. Those
# references are filled in from the label tables labels-main.tsv and
# labels-supplement.tsv (see cross-document-refs.lua), which this script
# writes from the numbers LaTeX assigned in the previous render. So when a
# figure or table is added, removed or moved, the first render uses stale
# numbers; the script then updates the tables and renders again, and stops
# with an error if the numbers have still not settled.
#
# Usage, from anywhere in the repository:
#   manuscript/render-submission.sh

set -euo pipefail

# Render from the repository root. Quarto starts R in the directory it is run
# from, and R activates renv, and so uses the package versions in renv.lock,
# only when it starts in the directory of the root .Rprofile.
cd "$(dirname "$0")/.."

documents=(main supplement)

# Print a document's label table from its .aux file: one line per figure,
# table and section label, with the text that a reference to it becomes in
# the other document. A figure or table line of the .aux file looks like
#   \newlabel{fig-qubit}{{S6}{12}{caption...}{figure.caption.9}{}}
# where S6 is the number LaTeX assigned. Sections are unnumbered, so their
# text is empty and a link to one is replaced by its link text alone.
print_labels() {
  awk '
    match($0, /^\\newlabel\{(fig|tbl|sec)-[^}]+\}\{\{[^}]*\}/) {
      entry = substr($0, RSTART, RLENGTH)
      sub(/^\\newlabel\{/, "", entry)
      sub(/\}$/, "", entry)
      split(entry, part, /\}\{\{/)
      label = part[1]
      number = part[2]
      if (label ~ /^sec-/) {
        print label "\t"
      } else if (number == "") {
        print "no number for " label " in " FILENAME > "/dev/stderr"
        exit 1
      } else {
        print label "\t" (label ~ /^fig-/ ? "Figure " : "Table ") number
      }
    }
  ' "manuscript/$1.aux"
}

render_documents() {
  local document
  for document in "${documents[@]}"; do
    quarto render "manuscript/$document.qmd" --to pdf
  done
}

# Rewrite the label tables from the last render. Returns 1 if either changed.
update_label_tables() {
  local document table changed=0
  for document in "${documents[@]}"; do
    table="manuscript/labels-$document.tsv"
    # `set -e` has no effect inside a function that is called as the
    # condition of an `if`, so stop explicitly when the labels cannot be read.
    print_labels "$document" > "$table.new" || exit 1
    if ! cmp -s "$table.new" "$table"; then
      changed=1
    fi
    mv "$table.new" "$table"
  done
  return "$changed"
}

# The filter needs both tables to exist, even before the first render.
for document in "${documents[@]}"; do
  touch "manuscript/labels-$document.tsv"
done

render_documents
if ! update_label_tables; then
  echo "The figure or table numbering changed; rendering again."
  render_documents
  if ! update_label_tables; then
    echo "error: the label tables changed again on the second render" >&2
    exit 1
  fi
fi

# Quarto only warns about a cross-reference it cannot resolve, and prints it
# as "?@fig-x"; LaTeX only warns about a link to a label that does not exist.
status=0
for document in "${documents[@]}"; do
  if grep -n -F '?@' "manuscript/$document.tex"; then
    echo "error: unresolved cross-references in $document.tex (above)" >&2
    status=1
  fi
  # A long warning wraps onto a second line of the log, so print that too.
  if grep -n -A 1 -E 'LaTeX Warning: (Hyper reference|Reference) ' "manuscript/$document.log"; then
    echo "error: links to missing labels in $document.tex (above)" >&2
    status=1
  fi
  # A figure or table that is taller than a page with its caption runs into
  # the bottom margin. LaTeX words the warning differently for those with the
  # "H" placement.
  if grep -n -E 'Float too large|Overfull \\vbox' "manuscript/$document.log"; then
    echo "error: figure or table too tall for its page in $document.tex (above)" >&2
    status=1
  fi
done
exit "$status"
