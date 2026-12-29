# Raw inputs

Unprocessed inputs that the scripts in `../code/` turn into the analysis-ready
files in `../data/`. Two preparation steps were applied before anything
landed here:

1. **Date-window filter.** Only samples collected (or, for negative controls,
   processed) between **2023-10-31** and **2023-12-22** inclusive are included,
   matching the date range used in the manuscript.
2. **Privacy scrub.** Personnel names are replaced with single-letter
   pseudonyms (`A`, `B`, …); internal sheet URLs, dropbox/drive references,
   and the airport-vendor name have been removed.

## File index

| Path | Description |
| --- | --- |
| `sample-log/dictionary.csv` | Column-rename + R column-type spec used by `code/01-prepare-metadata.qmd` to import the four sample-log tabs. |
| `sample-log/collected-samples.csv` | One row per collected wastewater sample (date, source, collection site, receiver, volume, …). |
| `sample-log/processed-samples.csv` | One row per nucleic-acid extraction performed on a collected sample. |
| `sample-log/extraction-aliquots.csv` | One row per extraction aliquot drawn from a processed sample. |
| `sample-log/submitted-for-sequencing.csv` | One row per aliquot submitted to MIT BioMicro Center for library prep and sequencing. |
| `bmc-email.txt` | Redacted text of the BMC notification email listing the 41 sequenced libraries with their index sequences. |
| `bcl-pr-libraries.tsv` | One row per BCL-PR-2025-08-11-a library: its BMC library ID, the extraction aliquot it was prepared from, and its BMC pool (A–H, 24 libraries each). From our map of extraction aliquot IDs to BMC library IDs (`2025-02-25_map-from-nao-to-bmc-ids.tsv`). |
| `qpcr/*.csv` | QuantStudio 3 export CSVs for each (date, target) qPCR plate. Two file types per plate: `Results` (per-well Cq calls) and `Amplification Data` (per-well, per-cycle fluorescence trajectories). The `# File Name:` header path in each file has been trimmed to just the `.eds` basename. |
| `qubit/measurements.csv` | Qubit fluorometer measurements (HS RNA and HS dsDNA assays) for each extracted sample, exported from a private Google Sheet. One row per extracted sample; assays in wide format. |
| `mgs/` | Results of SecureBio Detection's Viral Metagenomics Pipeline (mgs-workflow), one directory per pipeline run: `v2.3.0/` for the submission and `mclaren2026.1/` for the revision. |
| `mgs/v2.3.0/` | The submission's results: outputs of mgs-workflow v2.3.0, copied from the run on the BMC sequencing data (NAO-240212Esv). Subdirectories mirror the pipeline's output layout. `input/{index,run}-params.json` have had internal-bucket names replaced with `<bucket>` / `<private-bucket>` placeholders. Note: `input/pipeline-version{,-index}.txt` read `2.2.1`, but the run was actually v2.3.0 — the 2.3.0 release omitted the version-file bump (the 2.3.0 tag still ships `pipeline-version.txt` = `2.2.1`). The 2.3.0 provenance is confirmed by the run parameters (`n_reads_profile`, `r1_suffix`/`r2_suffix`, `quality_encoding`) and the consolidated `results/taxonomy/` output layout, both introduced in 2.3.0. |
| `mgs/mclaren2026.1/` | The revision's results, from a custom fork of mgs-workflow ([securebio/det-mclaren-2026-airplane-wastewater-mgs-workflow](https://github.com/securebio/det-mclaren-2026-airplane-wastewater-mgs-workflow), version 3.4.0.1+mclaren2026.1) run on two deliveries, NAO-240212Esv and BCL-PR-2025-08-11-a. Downloaded by `code/00-download-mgs.sh` and not committed: per delivery, all DOWNSTREAM results, one file per library and output type (read counts, Kraken2 and Bracken reports, fastp reports and FastQC-style QC tables, virus clade counts and duplicate-marked virus hits) and the `groups.tsv` mapping lanes to libraries; and the index's virus database (`index/`). The files that `code/03-prepare-mgs-data.qmd` reads are archived on Zenodo ([doi:10.5281/zenodo.25138393](https://doi.org/10.5281/zenodo.25138393)), in a tar file that `code/package-mgs-archive.sh` builds from the downloads and that unpacks into this directory. Committed: the run parameters in `params/` (`params-run.json` and `params-downstream.json` per delivery, and `params-index.json`, the same for both), copied from the downloads and redacted by hand: bucket names → `<bucket>`, the personal path prefix within a bucket → `<base_path>` (the index's version directory, `20261002`, is kept), Batch queue names → `<queue>`, local paths → `<local>/<file name>`. |
| `public/` | Inputs from external public sources (MA DPH COVID dashboard archive; the Kraken2 inspect files for the standard (2024-06-05) and PlusPF (2026-06-26) databases are too large to commit and are fetched on first run — see `public/DOWNLOAD.md`). |
