# hostassign host calls

Per-taxon host predictions for the vertebrate-infecting virus (VV) taxa in `data/vv-clade-counts.tsv.gz`, made with the `hostassign` tool (https://github.com/securebio/host-assign-experiment-public).

`hostassign` resolves each taxid against NCBI Virus record metadata and asks a decision model for the host group the virus circulates in (`primary_host`), a confidence, and a per-host-group probability.

The manuscript uses `results_v0.1.1_sp/` (model `jev-1.14.0`). The preparation script `code/04-prepare-human-virus-counts.qmd` reads `results_v0.1.1_sp/host_calls.tsv` and `results_v0.1.1_sp/dropped_taxids.tsv` and writes the human-virus count tables used by the manuscript.

The rank filter of the `results_v0.1.1_sp/` run keeps species-level and lower taxa. Of the 1,467 taxids given to it, 288 were dropped as above species and 2 (158465, 585065) were skipped for having no NCBI Virus nucleotide records, leaving 1,177 calls.

## Running it

`make_taxids.py` is Python and reads only files already in `data/`.

```sh
python3 hostassign/make_taxids.py                      # writes vv_taxids.tsv

cd ../host-assign-experiment-public

uv run hostassign \
  --taxids-tsv ../det-.../hostassign/vv_taxids.tsv \
  --out ../det-.../hostassign/results_v0.1.1_sp        # needs TYPESAFE_API_KEY
```

## Files

| File | Description |
| --- | --- |
| `make_taxids.py` | Writes `vv_taxids.tsv`: every taxid in `data/vv-clade-counts.tsv.gz` except the root, with its name and rank from `data/vv-taxonomy.tsv.gz`. |
| `vv_taxids.tsv` | The 1,467 taxids given to `hostassign`. |
| `results_v0.1.1_sp/host_calls.tsv` | One row per taxid: `primary_host` and its confidence, `reservoir_host`, the 13 per-host-group probabilities, `p_ww_human_source`, `p_evidence_sufficient`, and the share of host-annotated NCBI Virus records from humans. 1,177 rows. |
| `results_v0.1.1_sp/dropped_taxids.tsv` | The 288 taxids `hostassign`'s rank filter dropped as above species, with the reason. Two further taxids (158465, 585065) were skipped for having no NCBI Virus nucleotide records. |
