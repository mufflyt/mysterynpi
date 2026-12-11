# =============================================================================
# Generational suffixes: parse them out, and the father/son veto
# =============================================================================
#
# THE DEFECT CLASS THIS EXISTS FOR is the canonical false match in provider
# linkage: father and son, same name, same specialty, frequently the same
# practice address, distinguished by nothing in the record except JR against
# SR. A pipeline that strips suffixes as noise -- which parsing must do, since
# no name parser knows JR is not a surname -- and never looks at them again
# has deleted the only field that separates two real people.
#
# So the suffix is PARSED OUT, not thrown away: [extract_suffix()] runs on the
# raw string BEFORE [strip_name_noise()]/[parse_person()] (both of which
# delete suffix tokens), keeps the suffix in its own slot, and hands the rest
# of the name on.
# =============================================================================

# Recognised spellings -> canonical label. "V" is deliberately absent: it is
# an initial far more often than a fifth-of-name, and a rule that reads the V
# in "SAMUEL V ANAYA" as a suffix invents a generation from a middle initial.
SUFFIX_SPELLINGS <- c(
  JR = "JR", JNR = "JR", JUNIOR = "JR",
  SR = "SR", SNR = "SR", SENIOR = "SR",
  II = "II", "2ND" = "II",
  III = "III", "3RD" = "III",
  IV = "IV", "4TH" = "IV")

# Canonical label -> generation ordinal. JR and II are BOTH a second-of-name:
# the same man is styled "Jr" by one source and "II" by another, so comparing
# labels would manufacture a conflict out of house style. SR vs JR, and II vs
# III, are different people; JR vs II is the same generation written twice.
SUFFIX_GENERATION <- c(SR = 1L, JR = 2L, II = 2L, III = 3L, IV = 4L)

#' Normalise a recorded generational suffix to `JR`/`SR`/`II`/`III`/`IV`, or `NA`
#'
#' Case-insensitive, periods and surrounding whitespace ignored (`"Jr."` ->
#' `"JR"`). Everything unrecognised maps to `NA` -- an encoding this rule
#' cannot read must degrade to "decides nothing", never to a spurious veto.
#'
#' @param x character vector of recorded suffixes.
#' @return character vector of canonical labels, or `NA_character_`.
#' @export
normalize_suffix <- function(x) {
  u <- gsub("[.]", "", toupper(trimws(as.character(x))))
  out <- unname(SUFFIX_SPELLINGS[u])
  out[is.na(out)] <- NA_character_
  out
}

#' Pull the generational suffix out of a raw name string, keeping both parts
#'
#' Run this BEFORE [parse_person()] or [strip_name_noise()]: both treat
#' suffix tokens as noise and delete them, which is correct for parsing and
#' fatal for the father/son veto. Token-based like [strip_name_noise()], for
#' the same reason -- a regex alternation can match inside an accented name.
#'
#' When a string carries more than one recognised suffix token the LAST one
#' wins (suffixes trail), and all of them are removed from the name.
#'
#' COMMAS SURVIVE. The returned name keeps its commas (minus any left
#' dangling at the end), because [parse_person()]'s "Last, First" reversal
#' NEEDS them: an earlier version of this function split on commas and
#' rejoined with spaces, which silently turned `"Thomas, William"` into
#' `"Thomas William"` and handed the parser the surname as a given name.
#' The roster benchmark caught it -- three formatting-family pairs rejected
#' on a comma this function had eaten.
#'
#' @param x character vector of raw name strings.
#' @return data.frame with `name` (the string with suffix tokens removed,
#'   whitespace normalised, commas preserved) and `suffix` (canonical label
#'   or `NA`).
#' @export
extract_suffix <- function(x) {
  x <- as.character(x)
  res <- lapply(x, function(s) {
    if (is.na(s)) return(list(name = NA_character_, suffix = NA_character_))
    parts <- strsplit(s, "[[:space:]]+")[[1]]
    parts <- parts[nzchar(parts)]
    # detection strips punctuation; the KEPT tokens keep theirs, so the
    # commas parse_person() relies on survive
    canon <- normalize_suffix(gsub("[.,]", "", parts))
    # SUFFIXES TRAIL, NEVER LEAD. A token in the first position is a title,
    # not a generation -- "Sr." there is the religious title "Sister" (a nun,
    # e.g. a women-religious clinician: "Sr. Mary Josephine, CNM"), which
    # collides with the SR spelling of "Senior". No US name suffix leads a
    # name, so the lead position is excluded from detection entirely rather
    # than added to NAME_NOISE-style vocabulary, which cannot hold two
    # answers for one token.
    if (length(canon)) canon[1] <- NA_character_
    hit <- !is.na(canon)
    # a suffix token carrying the "Last, First" comma ("SMITH JR, JOHN")
    # leaves the comma behind; dropping it flipped surname and given name
    kept <- parts
    kept[hit] <- ifelse(grepl(",", parts[hit], fixed = TRUE), ",", "")
    nm <- paste(kept[nzchar(kept)], collapse = " ")
    nm <- gsub(",+", ",", gsub("[[:space:]]+,", ",", nm))
    nm <- gsub("[[:space:]]+", " ", trimws(gsub("[ ,]+$", "", nm)))
    list(name = nm,
         suffix = if (any(hit)) canon[max(which(hit))] else NA_character_)
  })
  data.frame(name = vapply(res, `[[`, character(1), "name"),
             suffix = vapply(res, `[[`, character(1), "suffix"),
             stringsAsFactors = FALSE)
}

#' Do two recorded generational suffixes agree, disagree, or decide nothing?
#'
#' THE VETO COMPARES GENERATIONS, NOT SPELLINGS. `JR` and `II` are both a
#' second-of-name and corroborate; `SR` vs `JR` and `II` vs `III` are
#' different people and conflict. Absence is `"uninformative"`, never a
#' conflict: most people carry no suffix, and a roster that omits `JR` has
#' not disagreed with a registry that records it.
#'
#' Note the asymmetry that makes this rule worth its keep: agreement is weak
#' (almost everyone agrees on "no suffix" -- which this rule reports as
#' uninformative, not agreement), but a conflict between two RECORDED
#' generations is close to the strongest single-field veto a name offers,
#' because the population it fires on -- same surname, same given name, one
#' generation apart -- is exactly the population every other name field
#' cannot separate.
#'
#' @param a,b character vectors of recorded suffixes, the same length. Raw
#'   spellings are fine; [normalize_suffix()] is applied internally.
#' @param na_action [character(1)] how to treat a missing value on either
#'   side: one of [NA_ACTIONS]. The default `"uninformative"` is the
#'   behaviour of every release before 0.10.0 -- absence decides nothing.
#'   `"warn"` does the same and says so once per call; `"error"` refuses
#'   to compare. Imputation is deliberately absent: an imputed name is a
#'   fabricated identity claim (srr G2.14a, G2.14b; G2.14c refused with
#'   reason in `R/missing_policy.R`).
#' @return character: `"corroborates"`, `"conflicts"`, or `"uninformative"`.
#' @export
suffix_agreement <- function(a, b, na_action = NA_ACTIONS) {
  # The policy this function always had, now selectable. The default
  # reproduces every previous release exactly; see R/missing_policy.R for
  # why imputation is not on the menu.
  na_action <- resolve_na_action(
    na_action,
    count_missing_values(a) + count_missing_values(b),
    "suffix")
  if (length(a) != length(b)) {
    stop("a and b must be the same length", call. = FALSE)
  }
  ga <- unname(SUFFIX_GENERATION[normalize_suffix(a)])
  gb <- unname(SUFFIX_GENERATION[normalize_suffix(b)])
  out <- rep("uninformative", length(ga))
  known <- !is.na(ga) & !is.na(gb)
  out[known] <- ifelse(ga[known] == gb[known], "corroborates", "conflicts")
  out
}
