#!/usr/bin/env bash
# Package the revision's MGS pipeline results for the public data archive
#
# Builds a tar archive of the pipeline results that
# code/03-prepare-mgs-data.qmd reads, from the files that 00-download-mgs.sh
# downloaded, for the libraries in data/libraries.tsv. The archive unpacks
# to mclaren2026.1/, with the layout the prep script expects under
# data-raw/mgs/:
#
#   mclaren2026.1/<delivery>/groups.tsv
#   mclaren2026.1/<delivery>/results_downstream/<group>_<output type>
#   mclaren2026.1/index/total-virus-db-annotated.tsv.gz
#
# The files are copied unchanged, with two exceptions. Each groups.tsv keeps
# only the rows of libraries in the library table. Each duplicate-marked
# hits file, which has one row per vertebrate-virus read, keeps every row
# but only the four columns that the prep script reads, which leaves out the
# reads' sequences, qualities and alignments.
#
# Usage: bash code/package-mgs-archive.sh <output tar file> [<downloads directory>]
# The downloads directory defaults to data-raw/mgs/mclaren2026.1. A relative
# output path is taken from the current directory, and a relative downloads
# directory from the repository root.
#
# Written with Claude Code (Anthropic); see "Use of AI" in code/README.md.

set -euo pipefail
[[ $# -eq 1 || $# -eq 2 ]] ||
  { echo "usage: $0 <output tar file> [<downloads directory>]" >&2; exit 2; }

# Make a path absolute. Fails if the path's directory doesn't exist, so that
# a mistyped output path stops the script here and not after the files are
# staged.
abs_path() {
  local dir
  dir="$(cd "$(dirname "$1")" && pwd)" || return 1
  echo "$dir/$(basename "$1")"
}
out="$(abs_path "$1")"
cd "$(dirname "$0")/.."
src="$(abs_path "${2:-data-raw/mgs/mclaren2026.1}")"

# Output types that are copied unchanged
copied_types="read_counts kraken clade_counts qc_basic_stats_raw qc_basic_stats_cleaned"
# Columns kept from the duplicate-marked hits files
hits_columns="seq_id,sim_dup_exemplar,aligner_taxid_lca,sim_dup_group_size"

stage="$(mktemp -d)"
trap 'rm -rf "$stage"' EXIT
root="$stage/mclaren2026.1"

for delivery in NAO-240212Esv BCL-PR-2025-08-11-a; do
  results="$delivery/results_downstream"
  mkdir -p "$root/$results"

  # The rows of groups.tsv whose library is in the library table. The
  # library table's first two columns are the library ID and the delivery;
  # the second column of groups.tsv has the form
  # "<lab>~<library ID>~<sequencing platform>".
  awk -F'\t' -v delivery="$delivery" '
    FNR == NR { if ($2 == delivery) keep[$1]; next }
    FNR == 1 { print; next }
    { split($2, part, "~"); if (part[2] in keep) print }
  ' data/libraries.tsv "$src/$delivery/groups.tsv" > "$root/$delivery/groups.tsv"

  # The delivery must have as many groups as libraries in the library table.
  n_libraries="$(awk -F'\t' -v d="$delivery" '$2 == d' data/libraries.tsv | wc -l)"
  n_groups="$(tail -n +2 "$root/$delivery/groups.tsv" | cut -f2,3 | sort -u | wc -l)"
  [[ "$n_libraries" -gt 0 && "$n_libraries" -eq "$n_groups" ]] ||
    { echo "$delivery: $n_libraries libraries but $n_groups groups" >&2; exit 1; }

  tail -n +2 "$root/$delivery/groups.tsv" | cut -f3 | sort -u |
    while read -r group; do
      for type in $copied_types; do
        cp "$src/$results/${group}_$type.tsv.gz" "$root/$results/"
      done

      # Keep the four columns, found by name in the header line. `gzip -n`
      # leaves the time out of the output, so that rerunning the script
      # writes identical files.
      hits="$results/${group}_duplicate_marked_hits.tsv.gz"
      gzip -dc "$src/$hits" |
        awk -F'\t' -v OFS='\t' -v columns="$hits_columns" '
          NR == 1 {
            for (i = 1; i <= NF; i++) position[$i] = i
            n = split(columns, name, ",")
            for (j = 1; j <= n; j++) {
              if (!(name[j] in position)) {
                print "missing column " name[j] > "/dev/stderr"
                exit 1
              }
              keep[j] = position[name[j]]
            }
          }
          {
            line = $keep[1]
            for (j = 2; j <= n; j++) line = line OFS $keep[j]
            print line
          }
          END { if (NR == 0) { print "no header line" > "/dev/stderr"; exit 1 } }
        ' | gzip -n > "$root/$hits"
    done
done

mkdir "$root/index"
cp "$src/index/total-virus-db-annotated.tsv.gz" "$root/index/"

# The files are already compressed, so the archive is a plain tar. The two
# settings keep macOS's extended file attributes out of the archive:
# COPYFILE_DISABLE stops macOS's tar from adding a "._" entry for each file
# (it has no effect on Linux), and --no-xattrs stops tar from writing the
# attributes into each entry's header.
COPYFILE_DISABLE=1 tar --no-xattrs -cf "$out" -C "$stage" mclaren2026.1
echo "Wrote $out: $(find "$root" -type f | wc -l | tr -d ' ') files"
