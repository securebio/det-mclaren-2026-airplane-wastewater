#!/usr/bin/env bash
# Download one delivery's MGS pipeline results for the revision
#
# Copies the pipeline's DOWNSTREAM results, unchanged and in the pipeline's
# layout, from S3 to data-raw/mgs/mclaren2026.1/<delivery>/, and the index's
# virus database to data-raw/mgs/mclaren2026.1/index/. Both are gitignored.
# README.md has the commands that were run.
#
# Usage: bash code/00-download-mgs.sh <results prefix> <delivery>
# Needs the AWS CLI, jq, and AWS credentials that can read the results and
# the index.
#
# Written with Claude Code (Anthropic); see "Use of AI" in code/README.md.

set -euo pipefail
[[ $# -eq 2 ]] || { echo "usage: $0 <results prefix> <delivery>" >&2; exit 2; }
cd "$(dirname "$0")/.."

prefix="${1%/}"
delivery="$2"
src="$prefix/$delivery"
out="data-raw/mgs/mclaren2026.1"
mkdir -p "$out/$delivery" "$out/index"

# All DOWNSTREAM results: one file per library (group) and output type.
aws s3 sync --only-show-errors \
  "$src/downstream/output/results_downstream/" \
  "$out/$delivery/results_downstream/"

# The DOWNSTREAM input mapping each lane to its library and group.
aws s3 cp --only-show-errors \
  "$prefix/launch-records/$delivery/downstream/groups.tsv" \
  "$out/$delivery/groups.tsv"

# Run parameters.
aws s3 cp --only-show-errors \
  "$src/run/output/input/params-run.json" "$out/$delivery/params-run.json"
aws s3 cp --only-show-errors \
  "$src/run/output/input/params-index.json" "$out/$delivery/params-index.json"
aws s3 cp --only-show-errors \
  "$src/downstream/output/input_downstream/params-downstream.json" \
  "$out/$delivery/params-downstream.json"

# The index's virus database.
ref_dir="$(jq -r .ref_dir "$out/$delivery/params-run.json")"
aws s3 cp --only-show-errors \
  "$ref_dir/results/total-virus-db-annotated.tsv.gz" \
  "$out/index/total-virus-db-annotated.tsv.gz"
