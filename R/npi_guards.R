# =============================================================================
# Guards and helpers around the NPI as a join key and as a registry record
# =============================================================================

#' Refuse a join on an NPI column that is mostly broken
#'
#' Call before joining on NPI. A join on a broken key does not fail: it
#' returns zero or few matches, which then reads as a linkage finding. This
#' stops the run instead, naming the counts and a few offending values.
#'
#' Two failures are checked:
#'
#' * More than `max_invalid` of the non-missing values fail [npi_luhn_ok()]
#'   (ten digits, leading 1 or 2, Luhn over the `80840` prefix). A Luhn check
#'   written without the prefix rejects every valid NPI; this catches the
#'   key such a check produced, and any key with the same symptom.
#' * Canonicalisation turned most values into `NA`: supply `raw`, the column
#'   before cleaning, and the run stops when more than half of its
#'   non-missing values are `NA` in `x`. A key that is entirely `NA` stops the
#'   run whether or not `raw` is supplied.
#'
#' `NA` values are not counted as invalid (a missing NPI is absence, not a
#' broken identifier), matching [npi_luhn_ok()].
#'
#' @param x vector of NPIs, the key about to be joined on.
#' @param context single string naming the join, used in the error message.
#' @param max_invalid largest tolerated share of invalid non-missing values.
#' @param raw optional vector, the same length as `x`, holding the values
#'   before canonicalisation.
#' @return `x`, invisibly, when the key passes.
#' @examples
#' assert_npi_key(c("1234567893", NA), "roster to NPPES")
#' try(assert_npi_key(c("1234567890", "1234567891"), "roster to NPPES"))
#' @export
assert_npi_key <- function(x, context, max_invalid = 0.05, raw = NULL) {
  if (!is.character(context) || length(context) != 1L || is.na(context)) {
    stop("context must be a single string", call. = FALSE)
  }
  if (!is.numeric(max_invalid) || length(max_invalid) != 1L || is.na(max_invalid) ||
      max_invalid < 0 || max_invalid > 1) {
    stop("max_invalid must be a single number in [0, 1]", call. = FALSE)
  }
  # numeric NPIs print in scientific notation through as.character()
  if (is.numeric(x)) x <- format(x, scientific = FALSE, trim = TRUE)
  x <- as.character(x)
  x[x %in% "NA"] <- NA
  if (!is.null(raw)) {
    if (length(raw) != length(x)) stop("raw must be the same length as x", call. = FALSE)
    raw <- as.character(raw)
    present <- !is.na(raw) & nzchar(trimws(raw))
    lost <- present & is.na(x)
    if (sum(present) && sum(lost) / sum(present) > 0.5) {
      stop(sprintf(paste0("NPI key for %s: canonicalisation turned %d of %d ",
                          "non-missing values into NA; e.g. %s"), context,
                   sum(lost), sum(present),
                   paste(utils::head(raw[lost], 3), collapse = ", ")), call. = FALSE)
    }
  }
  if (length(x) && all(is.na(x))) {
    stop(sprintf("NPI key for %s: all %d values are NA", context, length(x)),
         call. = FALSE)
  }
  ok <- npi_luhn_ok(x)
  bad <- !is.na(ok) & !ok
  n <- sum(!is.na(ok))
  if (n && sum(bad) / n > max_invalid) {
    stop(sprintf(paste0("NPI key for %s: %d of %d non-missing values (%.1f%%) are not ",
                        "valid NPIs (10 digits, Luhn with the 80840 prefix), above ",
                        "max_invalid = %s; e.g. %s"), context, sum(bad), n,
                 100 * sum(bad) / n, max_invalid,
                 paste(utils::head(x[bad], 3), collapse = ", ")), call. = FALSE)
  }
  invisible(x)
}

#' NPI status on a date
#'
#' Vectorised over all arguments (recycled to a common length). Returns one of
#' `"active"`, `"deactivated"`, `"reactivated"` or `"unknown"`.
#'
#' * `npi` missing or failing [npi_luhn_ok()], or `date` missing:
#'   `"unknown"`. A missing input never becomes `"active"`.
#' * No deactivation date and no reactivation date: `"active"`. This reads
#'   NPPES, where an active record carries a blank deactivation date. An NPI
#'   that was not found in the registry is not an active one: set its `npi`
#'   to `NA` before calling, or it will read as active.
#' * A reactivation date without a deactivation date: `"unknown"`
#'   (inconsistent record).
#' * `date` before the deactivation date: `"active"`.
#' * On or after deactivation: `"reactivated"` when the reactivation date
#'   falls on or after the deactivation and on or before `date`, otherwise
#'   `"deactivated"`.
#'
#' DEACTIVATION IS NOT RETIREMENT. NPPES deactivates an NPI for death, fraud,
#' a duplicate record or the provider's own request; a retired physician
#' usually keeps an active NPI. Nothing here returns `"retired"`, and a
#' `"deactivated"` status must not be reported as one.
#'
#' @param npi character vector of NPIs.
#' @param date `Date` (or coercible) vector: the date to evaluate on.
#' @param deactivation_date,reactivation_date `Date` (or coercible) vectors
#'   from NPPES; `NA` where none is recorded.
#' @return character vector of statuses.
#' @examples
#' npi_status_on("1234567893", as.Date("2024-06-01"),
#'               as.Date("2024-01-01"), as.Date("2024-03-01"))
#' @export
npi_status_on <- function(npi, date, deactivation_date, reactivation_date) {
  n <- max(length(npi), length(date), length(deactivation_date),
           length(reactivation_date))
  if (!length(npi) || !length(date)) return(character(0))
  npi <- rep_len(as.character(npi), n)
  date <- rep_len(as.Date(date), n)
  de <- rep_len(as.Date(deactivation_date), n)
  re <- rep_len(as.Date(reactivation_date), n)
  out <- rep("unknown", n)
  known <- !is.na(npi_luhn_ok(npi)) & npi_luhn_ok(npi) & !is.na(date)
  out[known & is.na(de) & is.na(re)] <- "active"
  has_de <- known & !is.na(de)
  out[has_de & date < de] <- "active"
  after <- has_de & date >= de
  out[after] <- "deactivated"
  out[after & !is.na(re) & re >= de & re <= date] <- "reactivated"
  out
}

.nppes_slot_columns <- function(nm, pattern) {
  key <- gsub("[^a-z0-9]+", "_", tolower(nm))
  hit <- regmatches(key, regexec(paste0("^", pattern, "_([0-9]+)$"), key))
  slot <- vapply(hit, function(h) if (length(h)) as.integer(h[length(h)]) else NA_integer_, 1L)
  stats::setNames(nm[!is.na(slot)], slot[!is.na(slot)])
}

#' The primary taxonomy from the NPPES taxonomy slots
#'
#' NPPES stores up to 15 taxonomy codes per NPI in
#' `Healthcare Provider Taxonomy Code_1` .. `_15`, each with a
#' `Healthcare Provider Primary Taxonomy Switch_1` .. `_15` of `"Y"`/`"N"`.
#' Column names are matched case-insensitively with any run of punctuation
#' or spaces read as `_`, so `healthcare_provider_taxonomy_code_1` and
#' `primary_taxonomy_switch_1` are accepted too.
#'
#' The code in the slot whose switch is `"Y"` is returned. When slots name
#' DIFFERENT codes as primary, the record is contradictory: `NA`, flagged in
#' `attr(, "multiple_primary")`. With no `"Y"`, `fallback = "none"` returns
#' `NA`; `fallback = "first"` returns slot 1 and counts the rows that used it
#' in `attr(, "n_fallback")`. The fallback never resolves multiple primaries.
#'
#' Pass the result to [is_physician_record()] to decide on the primary
#' taxonomy alone; that function reads every code it is given.
#'
#' @param df data frame of NPPES records.
#' @param fallback `"none"` or `"first"`.
#' @return character vector, one code per row, with attributes
#'   `multiple_primary` (logical) and `n_fallback` (integer).
#' @examples
#' df <- data.frame(`Healthcare Provider Taxonomy Code_1` = "363LW0102X",
#'                  `Healthcare Provider Primary Taxonomy Switch_1` = "N",
#'                  `Healthcare Provider Taxonomy Code_2` = "207V00000X",
#'                  `Healthcare Provider Primary Taxonomy Switch_2` = "Y",
#'                  check.names = FALSE)
#' nppes_primary_taxonomy(df)
#' @export
nppes_primary_taxonomy <- function(df, fallback = c("none", "first")) {
  fallback <- match.arg(fallback)
  if (!is.data.frame(df)) stop("df must be a data frame", call. = FALSE)
  codes <- .nppes_slot_columns(names(df), "(healthcare_provider_)?taxonomy_code")
  switches <- .nppes_slot_columns(names(df),
                                  "(healthcare_provider_)?primary_taxonomy_switch")
  if (!length(codes)) stop("df has no taxonomy code columns", call. = FALSE)
  slots <- sort(as.integer(intersect(names(codes), names(switches))))
  n <- nrow(df)
  out <- rep(NA_character_, n)
  multiple <- rep(FALSE, n)
  for (i in seq_len(n)) {
    prim <- vapply(slots, function(s) {
      sw <- toupper(trimws(as.character(df[[switches[[as.character(s)]]]][i])))
      cd <- trimws(as.character(df[[codes[[as.character(s)]]]][i]))
      if (!is.na(sw) && sw == "Y" && !is.na(cd) && nzchar(cd)) cd else NA_character_
    }, character(1))
    prim <- unique(prim[!is.na(prim)])
    if (length(prim) == 1L) out[i] <- prim
    if (length(prim) > 1L) multiple[i] <- TRUE
  }
  n_fallback <- 0L
  if (fallback == "first" && "1" %in% names(codes)) {
    first <- trimws(as.character(df[[codes[["1"]]]]))
    use <- is.na(out) & !multiple & !is.na(first) & nzchar(first)
    out[use] <- first[use]
    n_fallback <- sum(use)
  }
  attr(out, "multiple_primary") <- multiple
  attr(out, "n_fallback") <- n_fallback
  out
}

#' Probability that a first name is female, from a reference table
#'
#' FOR DESCRIBING A COHORT, NEVER FOR LINKING RECORDS. The blocking rule
#' [gender_agreement()] accepts only recorded codes, and a name-based guess
#' must not be fed to it: it converts absence of evidence into a veto (see
#' the header of `R/gender.R`). Use this to estimate the sex composition of a
#' roster when no record states it, and report the `source` column alongside.
#'
#' No name-frequency resource is bundled and none is assumed: `reference` is
#' required. Build it from a resource you can cite (for example SSA
#' first-name counts). `inst/extdata/synthetic_name_sex_reference.csv` is a
#' small synthetic table of invented names for examples and tests only.
#'
#' @param first_name character vector of first names.
#' @param reference data frame with columns `name`, `n_female`, `n_male`.
#'   Names are matched after `toupper(trimws())`; duplicate names are summed.
#' @param method `"reference"`, the only method: look the name up in
#'   `reference`.
#' @param band length-2 numeric: probabilities strictly inside the band are
#'   `"ambiguous"`; at or below the lower bound `"male"`, at or above the
#'   upper bound `"female"`.
#' @return data frame with `first_name`, `probability_female`, `assigned`
#'   (`"female"`, `"male"`, `"ambiguous"`, or `NA` when the name is missing or
#'   not in the reference), and `source` (`"reference"` or `NA`).
#' @examples
#' ref <- read.csv(system.file("extdata", "synthetic_name_sex_reference.csv",
#'                             package = "mysterynpi"))
#' infer_sex_from_name(c("Zorvella", "Quintar", "Mapley", "Nobody"), ref)
#' @export
infer_sex_from_name <- function(first_name, reference, method = "reference",
                                band = c(0.2, 0.8)) {
  method <- match.arg(method)
  if (!is.data.frame(reference) ||
      !all(c("name", "n_female", "n_male") %in% names(reference))) {
    stop("reference must be a data frame with columns name, n_female, n_male",
         call. = FALSE)
  }
  if (!is.numeric(band) || length(band) != 2L || anyNA(band) || band[1] > band[2] ||
      band[1] < 0 || band[2] > 1) {
    stop("band must be two increasing probabilities in [0, 1]", call. = FALSE)
  }
  ref_key <- toupper(trimws(as.character(reference$name)))
  f <- tapply(as.numeric(reference$n_female), ref_key, sum, na.rm = TRUE)
  m <- tapply(as.numeric(reference$n_male), ref_key, sum, na.rm = TRUE)
  key <- toupper(trimws(as.character(first_name)))
  hit <- match(key, names(f))
  total <- f[hit] + m[hit]
  p <- unname(ifelse(!is.na(total) & total > 0, f[hit] / total, NA_real_))
  assigned <- ifelse(p >= band[2], "female", ifelse(p <= band[1], "male", "ambiguous"))
  data.frame(first_name = as.character(first_name), probability_female = p,
             assigned = assigned, source = ifelse(is.na(p), NA_character_, method),
             stringsAsFactors = FALSE)
}

#' Sex from the best available source, recording which one
#'
#' Takes the NPPES recorded code first, then board data, then name inference,
#' per row. Recorded codes go through [normalize_gender()]; an inferred
#' `"ambiguous"` or `NA` decides nothing. The `source` column says which
#' source decided each row, so inferred values can be reported separately
#' and kept out of [gender_agreement()].
#'
#' @param nppes_sex,board_sex recorded sex codes (any encoding
#'   [normalize_gender()] accepts), or `NULL` when the source is absent.
#' @param inferred output of [infer_sex_from_name()], or `NULL`.
#' @return data frame with `sex` (`"F"`, `"M"`, `NA`) and `source`
#'   (`"nppes"`, `"board"`, `"name_inference"`, `NA`).
#' @examples
#' sex_waterfall(c("F", NA, NA), c(NA, "Male", NA),
#'               data.frame(assigned = c("male", "female", "ambiguous")))
#' @export
sex_waterfall <- function(nppes_sex = NULL, board_sex = NULL, inferred = NULL) {
  inf <- if (is.null(inferred)) NULL else
    c(female = "F", male = "M")[as.character(inferred$assigned)]
  layers <- list(nppes = if (!is.null(nppes_sex)) normalize_gender(nppes_sex),
                 board = if (!is.null(board_sex)) normalize_gender(board_sex),
                 name_inference = unname(inf))
  layers <- layers[!vapply(layers, is.null, logical(1))]
  lens <- unique(lengths(layers))
  if (length(lens) > 1L) stop("all sources must be the same length", call. = FALSE)
  n <- if (length(lens)) lens else 0L
  sex <- rep(NA_character_, n)
  source <- rep(NA_character_, n)
  for (nm in names(layers)) {
    take <- is.na(sex) & !is.na(layers[[nm]])
    sex[take] <- layers[[nm]][take]
    source[take] <- nm
  }
  data.frame(sex = sex, source = source, stringsAsFactors = FALSE)
}

# match_npi() promises a partition: every roster id in exactly one of
# matches/review/unmatched, exactly once. Ties go to review, never dropped or
# duplicated; a breach here is a package bug, so it errors rather than warns.
.assert_one_row_per_id <- function(partitions, ids, id) {
  out_ids <- unlist(lapply(partitions[c("matches", "review", "unmatched")],
                           function(p) as.character(p[[id]])), use.names = FALSE)
  if (length(out_ids) != length(ids) || anyDuplicated(out_ids) ||
      !setequal(out_ids, ids)) {
    stop(sprintf(paste0("match_npi() internal error: %d input ids but %d output rows ",
                        "(%d duplicated, %d missing)"), length(ids), length(out_ids),
                 sum(duplicated(out_ids)), length(setdiff(ids, out_ids))),
         call. = FALSE)
  }
  invisible(TRUE)
}
