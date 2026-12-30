# Cleaning scripts

Quarto scripts that turn the raw inputs in `../data-raw/` into the
analysis-ready files in `../data/`.

`00-download-mgs.sh` downloads the revision's MGS pipeline results from
S3, which are not public, into `data-raw/mgs/mclaren2026.1/` (not
committed). It needs the AWS CLI and jq, and was run once per delivery
(bucket and path redacted):

```sh
bash code/00-download-mgs.sh s3://<bucket>/<base_path>/mclaren2026.1 NAO-240212Esv
bash code/00-download-mgs.sh s3://<bucket>/<base_path>/mclaren2026.1 BCL-PR-2025-08-11-a
```

`package-mgs-archive.sh` builds the public archive of these results from the
downloads: a tar file of the results that `03-prepare-mgs-data.qmd`
reads, for the libraries in `data/libraries.tsv`. The script's header
describes the archive's layout and the two kinds of file that it
changes.

```sh
bash code/package-mgs-archive.sh mclaren2026.1.tar
```

The archive is on Zenodo
([doi:10.5281/zenodo.25138393](https://doi.org/10.5281/zenodo.25138393)).
Unpacking it into `data-raw/mgs/`, with the commands in the main
`README.md`, takes the place of the downloads from S3.

The cleaning scripts start from the committed files;
`03-prepare-mgs-data.qmd` also reads the pipeline results, from the
unpacked archive or the downloads. Render in order:

```sh
quarto render code/01-prepare-metadata.qmd
quarto render code/02-prepare-qc-data.qmd
quarto render code/03-prepare-mgs-data.qmd
quarto render code/04-prepare-human-virus-counts.qmd
```

`03-prepare-mgs-data-legacy.qmd` is the original submission's MGS prep,
kept to rebuild the submitted manuscript's phyloseq objects from the
committed results in `data-raw/mgs/v2.3.0/`.

`_helpers.R` contains small inlined copies of helpers originally from
the [naoutils](https://github.com/securebio/naoutils-rpkg) package
(commit `975a97a`): qPCR Results CSV parsing and Kraken2 report
parsing. Inlining lets these scripts depend only on packages on
CRAN / Bioconductor.

| Script | Inputs | Outputs |
| --- | --- | --- |
| `00-download-mgs.sh` | Pipeline results on S3 | `data-raw/mgs/mclaren2026.1/` |
| `package-mgs-archive.sh` | `data/libraries.tsv`, `data-raw/mgs/mclaren2026.1/` (downloaded) | The archive, a tar file named on the command line |
| `01-prepare-metadata.qmd` | `data-raw/sample-log/*.csv`, `data-raw/bmc-email.txt`, `data-raw/bcl-pr-libraries.tsv`, `data/deliveries.tsv` (checked, not written) | `data/processed-samples-metadata.rds`, `data/libraries.tsv` |
| `02-prepare-qc-data.qmd` | `data-raw/qpcr/*_Results_*.csv`, `data-raw/qubit/measurements.csv` | `data/qpcr.rds`, `data/qubit.rds` |
| `03-prepare-mgs-data.qmd` | `data/libraries.tsv`, `data-raw/mgs/mclaren2026.1/` (unpacked from the archive, or downloaded), `data-raw/public/kraken-pluspf_20260626-inspect.txt` (fetched on first run) | `data/library-stats.tsv`, `data/kraken.tsv.gz`, `data/vv-clade-counts.tsv.gz`, `data/vv-cluster-sizes.tsv.gz`, `data/kraken-taxonomy.tsv.gz`, `data/vv-taxonomy.tsv.gz`, `data/vv-infection-status.tsv.gz` |
| `04-prepare-human-virus-counts.qmd` | `data/vv-clade-counts.tsv.gz`, `data/vv-cluster-sizes.tsv.gz`, `data/vv-taxonomy.tsv.gz`, `hostassign/results_v0.1.1_sp/host_calls.tsv`, `hostassign/results_v0.1.1_sp/dropped_taxids.tsv`, `data/libraries.tsv`, `data/library-stats.tsv`, `data/processed-samples-metadata.rds` | `data/vv-host-classification.tsv`, `data/hv-clade-counts.tsv.gz`, `data/hv-clade-counts-at-depth.tsv.gz` |
| `03-prepare-mgs-data-legacy.qmd` | `data/libraries-legacy.tsv`, `data/processed-samples-metadata.rds`, `data-raw/mgs/v2.3.0/`, `data-raw/public/kraken-standard_20240605-inspect.txt` (fetched on first run) | `data/kraken-phyloseq.rds`, `data/hv-phyloseq.rds` |

The Massachusetts COVID-19 dashboard archive
(`data-raw/public/archived-covid-19-dashboard-2023-2024.xlsx`) has no
cleaning step. The submitted manuscript read it directly; the revised
manuscript uses neither it nor `data/qpcr.rds`.

## Use of AI

The scripts written for the revision relied heavily on AI. Claude Code
(Anthropic), running Claude Opus 5, Opus 5.5 and Fable 5.2, wrote all
of the code in the files below and drafted their text. The authors
directed and reviewed the work, and rewrote parts of the text.

- `00-download-mgs.sh`, `package-mgs-archive.sh`,
  `03-prepare-mgs-data.qmd` and `04-prepare-human-virus-counts.qmd`,
  which are new in the revision;
- the revision's changes to `01-prepare-metadata.qmd`, `_helpers.R` and
  this README.

The original submission's code was written without AI tools. Claude
Code was then used to extract that code from a private notebook into
this repository, to scrub private details, and to write the README
files and code comments.
