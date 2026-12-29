## Helpers used across code/*.qmd
##
## These are minimal inlined copies of functions originally provided by
## the naoutils package (https://github.com/securebio/naoutils-rpkg) at
## commit 975a97a, kept here so the cleaning scripts have no external
## R-package dependency beyond what is on CRAN/Bioconductor.

# qPCR --------------------------------------------------------------------

#' Column types for QuantStudio 'Results' / 'Standard Curve Result' CSVs.
qpcr_results_col_types <- readr::cols(
  Well = "i",
  `Well Position` = "c",
  Sample = "c",
  Target = "c",
  Task = "c",
  Reporter = "c",
  Quencher = "c",
  `Amp Status` = "c",
  # Cq is either a number or "Undetermined", so read in as character first
  Cq = "c",
  `Cq Mean` = "n",
  `Cq Confidence` = "n",
  `Cq SD` = "n",
  `Auto Threshold` = "l",
  Threshold = "n",
  `Auto Baseline` = "l",
  `Baseline Start` = "i",
  `Baseline End` = "i",
  Omit = "l"
)

qpcr_amp_col_types <- readr::cols(
  Well = "i",
  `Well Position` = "c",
  `Cycle Number` = "i",
  Target = "c",
  Rn = "n",
  dRn = "n",
  Sample = "c",
  Omit = "l"
)

#' Tidy the column names and split the well position into row and column;
#' shared by both QuantStudio readers.
clean_qpcr_common <- function(x) {
  x |>
    janitor::clean_names() |>
    tidyr::separate(well_position,
      into = c("row", "column"), sep = 1, remove = FALSE
    ) |>
    dplyr::mutate(
      column = as.integer(column) |> ordered(levels = 1:12),
      row = ordered(row, levels = LETTERS[1:8])
    )
}

#' Read a QuantStudio 'Results' CSV.
read_qpcr_results_csv <- function(file) {
  present_cols <- readr::read_csv(
    file,
    comment = "#", n_max = 0, show_col_types = FALSE, progress = FALSE
  ) |>
    names()
  cts <- qpcr_results_col_types
  cts$cols <- cts$cols[intersect(names(cts$cols), present_cols)]

  readr::read_csv(file, comment = "#", col_types = cts) |>
    clean_qpcr_common() |>
    dplyr::mutate(
      cq = ifelse(cq == "Undetermined", NA, cq) |> as.numeric(),
      cq_status = ifelse(is.na(cq), "Undetermined", "Determined")
    )
}

#' Read a QuantStudio 'Amplification Data' CSV.
read_qpcr_amplification_csv <- function(file) {
  readr::read_csv(file, comment = "#", col_types = qpcr_amp_col_types) |>
    clean_qpcr_common()
}

# Kraken ------------------------------------------------------------------

kraken_col_names <- c(
  "clade_fragments_percent",
  "clade_fragments",
  "node_fragments",
  "minimizers_total",
  "minimizers_distinct",
  "rank_code",
  "taxid",
  "scientific_name",
  "rank_level",
  "taxonomy"
)

#' Read one or more Kraken2 standard sample reports or inspect files
#'
#' Can use with `minizers = FALSE` to read an inspect file.
read_kraken_reports <- function(files, minimizers, id = "file", num_threads = 1) {
  if (minimizers) {
    cts <- "nnnnncic"; cns <- kraken_col_names[1:8]
  } else {
    cts <- "nnncic";   cns <- kraken_col_names[c(1:3, 6:8)]
  }
  if (is.null(names(files))) names(files) <- files
  if (is.null(id)) id <- rlang::zap()
  files |>
    purrr::map(\(x) {
      # Skip the leading "#" header lines by counting them, because
      # `comment = "#"` would also cut taxon names that contain a "#", such as
      # "Rickettsia rickettsii str. Hlp#2".
      header <- readr::read_lines(x, n_max = 100)
      d <- readr::read_tsv(x,
        col_names = cns, col_types = cts,
        skip = sum(dplyr::cumall(startsWith(header, "#"))), quote = "",
        trim_ws = FALSE, progress = FALSE, num_threads = num_threads
      )
      stopifnot(nrow(readr::problems(d)) == 0)
      d
    }) |>
    purrr::list_rbind(names_to = id) |>
    dplyr::mutate(
      rank_level = scientific_name |>
        stringr::str_extract("^ *") |>
        stringr::str_length() |>
        (\(x) x %/% 2L)(),
      scientific_name = stringr::str_replace(scientific_name, "^ *", "")
    )
}

#' Add a `taxonomy` column to a Kraken report giving the full lineage
#' path, such as
#' `R__root;R1__cellular organisms;D__Bacteria;K__Pseudomonadati;P__Pseudomonadota;`
#' for the phylum Pseudomonadota. The code before each name is Kraken2's code
#' for the taxon's rank: a letter for a standard rank (`D` for domain, `P` for
#' phylum), or a letter and a number for a rank between two standard ranks
#' (`R1` for a taxon
#' one step below the root).
kraken_add_taxonomy <- function(x) {
  stopifnot(all(c("rank_code", "scientific_name", "rank_level") %in% names(x)))
  node <- stringr::str_c(x$rank_code, "__", x$scientific_name, ";")
  lvl <- x$rank_level
  # In the report's depth-first order, a row's ancestor at depth d is the last
  # row at depth d at or above it. For each depth, `idx` points to that row
  # (0 before any row at that depth); rows shallower than d get "".
  entries <- purrr::map(0:max(lvl), \(d) {
    idx <- cummax(ifelse(lvl == d, seq_along(lvl), 0L))
    ifelse(lvl >= d, node[dplyr::na_if(idx, 0L)], "")
  })
  tibble::add_column(x, taxonomy = purrr::exec(stringr::str_c, !!!entries))
}
