# External downloads

This directory holds inputs that come from external public sources.

## Committed

- `archived-covid-19-dashboard-2023-2024.xlsx` — Massachusetts Department of
  Public Health COVID-19 dashboard archive. Downloaded from
  <https://www.mass.gov/info-details/covid-19-reporting>. The submitted
  manuscript used only the *County Data* sheet, filtered to Suffolk,
  Norfolk, and Middlesex counties; the revised manuscript does not use
  the file.

## Not committed (download on first run)

- `kraken-pluspf_20260626-inspect.txt` — Inspect file (4.3 MB) for the
  Kraken2 PlusPF reference database (build 2026-06-26), which the
  revision's runs of the MGS pipeline used.
  `code/03-prepare-mgs-data.qmd` downloads it on first run if missing.

  Source URL:
  <https://genome-idx.s3.amazonaws.com/kraken/pluspf_20260626/inspect.txt>

- `kraken-standard_20240605-inspect.txt` — Inspect file (3.5 MB) for
  the Kraken2 standard reference database (build 2024-06-05), which the
  submission's pipeline run (v2.3.0) used.
  `code/03-prepare-mgs-data-legacy.qmd` downloads it on first run if
  missing.

  Source URL:
  <https://genome-idx.s3.amazonaws.com/kraken/standard_20240605/inspect.txt>

  To pre-download manually:

  ```sh
  curl -L -o data-raw/public/kraken-standard_20240605-inspect.txt \
      https://genome-idx.s3.amazonaws.com/kraken/standard_20240605/inspect.txt
  ```
