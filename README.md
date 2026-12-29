# Time-matched comparison of composite airplane wastewater and municipal wastewater for metagenomic viral surveillance — code and data

Companion repository for *Time-matched comparison of composite airplane
wastewater and municipal wastewater for metagenomic viral surveillance* by
McLaren et al. Contains the raw inputs, the cleaning pipeline, the cleaned
analysis-ready files, and the Quarto source for the manuscript.

A preprint of an earlier version of the manuscript is on medRxiv, under
the title *Metagenomic sequencing of composite airplane wastewater for
surveillance of emerging viruses*
([doi:10.64898/2026.01.29.26343714](https://doi.org/10.64898/2026.01.29.26343714)).

## Layout

```
data-raw/     Raw inputs (sample-log exports, instrument CSVs, MGS pipeline outputs, …)
code/         Quarto scripts that turn data-raw/ into data/
data/         Cleaned, analysis-ready inputs read by the manuscript
manuscript/   Quarto source for the paper (main text in _main.qmd, supplement in _supplement.qmd)
hostassign/   Host calls for each virus taxon, read by the last cleaning script
renv.lock     Pinned R package versions (managed by renv)
.Rprofile     Activates renv and pins the CRAN mirror to a PPM snapshot
```

See per-directory `README.md` files in `data-raw/`, `code/`, `data/`, and
`hostassign/` for file-level details.

## Reproducing the manuscript

### Prerequisites

- R 4.6 (the version captured in `renv.lock`)
- [Quarto](https://quarto.org/) 1.8 or later
- For the PDFs, a LaTeX installation, such as TinyTeX
  (`quarto install tinytex`), with the packages that ASM's class
  `manuscript/asmarticle.cls` loads. TinyTeX can lack `gensymb` and
  `glossaries`; `tlmgr install gensymb glossaries` adds them.

### Steps

1. **Restore the R package environment.** From the repository root, in R:

   ```r
   install.packages("renv")
   renv::restore()
   ```

   This installs ~220 packages — `tidyverse`, `phyloseq` from Bioconductor,
   `speedyseq` from GitHub, `lme4`, etc. — into a project-local library
   (`renv/library/`). Your system R library is untouched.

2. **Render the cleaning scripts in order.**
   `code/03-prepare-mgs-data.qmd` reads the revision's MGS pipeline
   results, which are not committed but archived on Zenodo
   ([doi:10.5281/zenodo.25138393](https://doi.org/10.5281/zenodo.25138393)).
   Download the archive (1.0 GB) and unpack it into `data-raw/mgs/`
   first. From the repository root:

   ```sh
   curl -L -o mclaren2026.1.tar \
       "https://zenodo.org/records/25138393/files/mclaren2026.1.tar?download=1"
   tar -xf mclaren2026.1.tar -C data-raw/mgs
   rm mclaren2026.1.tar
   ```

   Then render the scripts:

   ```sh
   quarto render code/01-prepare-metadata.qmd
   quarto render code/02-prepare-qc-data.qmd
   quarto render code/03-prepare-mgs-data.qmd
   quarto render code/04-prepare-human-virus-counts.qmd
   ```

   On the first render of `code/03-prepare-mgs-data.qmd`, the Kraken2
   PlusPF inspect file (4.3 MB) is downloaded to `data-raw/public/` from
   the Kraken2 maintainers' public URL. The resulting cleaned files
   appear in `data/`.

   `code/03-prepare-mgs-data-legacy.qmd` rebuilds the original
   submission's phyloseq objects from the committed results in
   `data-raw/mgs/v2.3.0/`. On its first render, the notebook downloads
   the Kraken2 standard-DB inspect file (3.5 MB) the same way.

   You can skip all four if you trust the committed `data/` contents.
   Skipping `03` also avoids downloading the archive.

3. **Render the manuscript.** From the repository root:

   ```sh
   # Render html and pdf output formats
   quarto render manuscript/index.qmd
   # Or, render just one or the other output format
   quarto render manuscript/index.qmd --to html
   quarto render manuscript/index.qmd --to pdf
   ```

   `index.qmd` is the whole manuscript in one document. Its text and code
   are in two files that it includes: `_main.qmd` (the main text) and
   `_supplement.qmd` (the supplement). The header options are in
   `_metadata.yml`.

   The journal takes the main text and the supplement as separate
   documents. To render those:

   ```sh
   manuscript/render-submission.sh
   ```

   This writes `main.tex` and `main.pdf` from `main.qmd`, which includes
   `_main.qmd`, and `supplement.pdf` from `supplement.qmd`, which
   includes `_supplement.qmd`. `supplement.qmd` also includes
   `_main.qmd` with its output hidden, because the supplement's tables
   and figures use results computed in the main text; rendering the
   supplement therefore reruns the main text's code.

   A reference from one document to a figure, table or section of the
   other, such as "Figure S1" in the main text, is filled in from the
   label tables `labels-main.tsv` and `labels-supplement.tsv`. The
   script rewrites the tables from the
   numbers LaTeX assigned and renders a second time if a number has
   changed; commit the tables when they change. It exits with an error
   if a cross-reference is left unresolved, a link points at a label
   that does not exist, or a figure or table is too tall to fit on a page
   with its caption.

## Provenance

This repository was extracted from a larger private research notebook.
The cleaning scripts in `code/` were rewritten to read from the raw inputs
in `data-raw/` so that the full pipeline can be reproduced from the
committed sources alone, without access to the upstream Google Sheets,
private S3 buckets, or other internal-only systems. The one exception is
the revision's MGS data prep (`code/03-prepare-mgs-data.qmd`), which reads
pipeline outputs from the Zenodo archive described above. The tables that
the prep writes to `data/` are committed, so the manuscript can be rendered
without the archive.

Before being committed, the raw inputs were privacy-scrubbed and
restricted to the manuscript date window; see `data-raw/README.md` for
details.

## Third-party files

These files in `manuscript/` come from other sources and keep their own
license terms, not the MIT license in `LICENSE.md`:

- `asmarticle.cls`, ASM's LaTeX class, is under the LaTeX Project Public
  License 1.3c.
- `asm.dtx` and `asm.ins`, the class's source files, and ASM's logo,
  `journals_logo_w_asm_logo_stacked_(1).jpg`, are under the terms in
  `asm.ins`, which asks that the three be distributed together. The
  manuscript's PDFs leave the logo out.
- `american-society-for-microbiology.csl`, from the Citation Style
  Language project, is under CC BY-SA 3.0. It has one change, which is
  marked in the file.
