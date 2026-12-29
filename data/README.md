# Cleaned analysis inputs

Files produced by the scripts in `../code/` from the raw inputs in
`../data-raw/` and the host calls in `../hostassign/`.
`../manuscript/_main.qmd` reads neither `qpcr.rds` nor the two phyloseq
objects.

Most files here are generated, but a few small tables are entered by
hand and used as-is (currently only `deliveries.tsv`).

All files here are committed, including the tables that the revision's
code writes, so that the manuscript can be rendered without the MGS
pipeline results, which are not committed. The original
submission's `libraries.tsv`, which the revision's code replaces, is
kept as `libraries-legacy.tsv`.

| File | Description |
| --- | --- |
| `processed-samples-metadata.rds` | One row per PR extraction (processed sample), with the collection fields of the collected sample that the extraction came from. The manuscript takes each library's sample type, source and collection date from this table. Produced by `code/01-prepare-metadata.qmd`. |
| `libraries.tsv` | One row per sequencing library of the revision's two deliveries (NAO-240212Esv, BCL-PR-2025-08-11-a) that was made from a sample in the sample log, with library-level fields such as the processed sample and ribodepletion. The manuscript's table of libraries starts from this file. Produced by `code/01-prepare-metadata.qmd`. |
| `deliveries.tsv` | One row per sequencing delivery: library prep and sequencing labs, kits, instrument, flow cell and read layout. The manuscript's code joins these fields to its table of libraries but uses none of them. Entered by hand; `code/01-prepare-metadata.qmd` checks the table against `libraries.tsv`. |
| `qpcr.rds` | One row per qPCR well across 14 QuantStudio plates (SARS-CoV-2 and PMMoV targets). Not used by the revised manuscript. Produced by `code/02-prepare-qc-data.qmd`. |
| `qubit.rds` | One row per (sample × Qubit assay) measurement, in long format. The manuscript's results on total nucleic-acid concentrations use this table. Produced by `code/02-prepare-qc-data.qmd`. |
| `library-stats.tsv` | One row per library in `libraries.tsv`, with three counts of read pairs: sequenced, subsampled for Kraken2 profiling, and subsampled and passing fastp. The manuscript reports sequencing depth from these counts and uses them as the denominators of relative abundances. Produced by `code/03-prepare-mgs-data.qmd`. |
| `kraken.tsv.gz` | Kraken2 clade counts of each library's subsampled read pairs that passed fastp, by taxon and ribosomal status. The manuscript uses these counts for the overall taxonomic composition of the samples and the relative abundances of the reference taxa. Produced by `code/03-prepare-mgs-data.qmd`. |
| `vv-clade-counts.tsv.gz` | The pipeline's clade counts of vertebrate-infecting virus (VV) reads, per library and taxon. The human-virus counts are derived from this table, and the supplement uses the table to compare estimates with and without the restriction to human-virus reads. Produced by `code/03-prepare-mgs-data.qmd`. |
| `vv-cluster-sizes.tsv.gz` | The number of duplicate clusters of VV reads, per library, taxon of the exemplar read, and cluster size. Not read by the manuscript; `code/04-prepare-human-virus-counts.qmd` computes `hv-clade-counts-at-depth.tsv.gz` from this table. Produced by `code/03-prepare-mgs-data.qmd`. |
| `kraken-taxonomy.tsv.gz` | The name, rank and ancestors at the standard ranks of each taxon in `kraken.tsv.gz`. The manuscript uses this table to select the Kraken2 counts of particular taxa by name, rank or lineage. Produced by `code/03-prepare-mgs-data.qmd`. |
| `vv-taxonomy.tsv.gz` | The name, rank and ancestors at the standard ranks of each virus taxon in `vv-clade-counts.tsv.gz`. The manuscript uses this table to look up virus taxa by name and rank. Produced by `code/03-prepare-mgs-data.qmd`. |
| `vv-infection-status.tsv.gz` | The virus database's infection-status codes for humans, primates, mammals, vertebrates and birds, for the taxa in `vv-taxonomy.tsv.gz`, keyed by taxid. Not used by the manuscript. Produced by `code/03-prepare-mgs-data.qmd`. |
| `vv-host-classification.tsv` | One row per taxon in `vv-taxonomy.tsv.gz`, with `hostassign`'s human-source score for the taxon and whether the reads assigned directly to the taxon count as human-virus reads. The manuscript's Methods cite this table as the record of each taxon's classification. Produced by `code/04-prepare-human-virus-counts.qmd`. |
| `hv-clade-counts.tsv.gz` | The clade counts of `vv-clade-counts.tsv.gz` restricted to human-virus reads, per library and taxon. The manuscript's relative abundances of human-virus genera come from this table. Produced by `code/04-prepare-human-virus-counts.qmd`. |
| `hv-clade-counts-at-depth.tsv.gz` | The number of distinct (deduplicated) human-virus reads expected when a library is rarefied to a common sequencing depth, per library and taxon. The manuscript's comparisons of distinct reads use this table. Produced by `code/04-prepare-human-virus-counts.qmd`. |
| `kraken-phyloseq.rds`, `hv-phyloseq.rds` | The submission's Kraken2 and human-virus counts for NAO-240212Esv (mgs-workflow v2.3.0), as `phyloseq` objects. Read by the submitted manuscript, not the revised one. Produced by `code/03-prepare-mgs-data-legacy.qmd`. |
| `libraries-legacy.tsv` | The original submission's `libraries.tsv`: one row per sequencing library of NAO-240212Esv (41 total). Not used by the revised manuscript; `code/03-prepare-mgs-data-legacy.qmd` reads this file to build the phyloseq objects. No longer regenerated. |
