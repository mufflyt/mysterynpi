# =============================================================================
# Physician vs non-physician clinician: degree tokens and NUCC taxonomy
# =============================================================================
#
# THE DEFECT CLASS THIS EXISTS FOR: a physician cohort that admits mid-level
# clinicians. Two real failures, both from the private_equity OB/GYN matcher:
#
#   * a certified nurse midwife whose roster name read "Cindy Joslyn, MD"
#     passed the MD/DO check on that appended "MD", although NPPES recorded
#     her as CNM with a 367A00000X taxonomy;
#   * NPPES credential text was tested with `"MEDICAL" in tokens`, so any
#     record whose credential text mentioned the WORD "medical" (e.g.
#     "MEDICAL DIRECTOR") read as an MD.
#
# The rules: a physician degree is a TOKEN (MD, DO, MBBS ...), never a word
# that merely contains or suggests one; parenthesised text ("formerly MD") is
# history, not a credential; and a non-physician taxonomy code outranks any
# free-text credential, because the taxonomy is what NPPES enrols on.
# =============================================================================

#' NUCC taxonomy prefixes for non-physician clinicians
#'
#' Named character vector: NUCC code prefix -> NUCC classification. A record
#' carrying any code that starts with one of these is a non-physician
#' clinician for [is_physician_record()], whatever its credential text says.
#'
#' Source: NUCC Health Care Provider Taxonomy code set, version 25.0
#' (`nucc_taxonomy_250.csv`, <https://www.nucc.org/>), checked 2026-12-09.
#' `367` covers the whole NUCC "367" family under "Physician Assistants &
#' Advanced Practice Nursing Providers": `367500000X` Nurse Anesthetist,
#' Certified Registered; `367A00000X` Advanced Practice Midwife;
#' `367H00000X` Anesthesiologist Assistant. `374T00000X` is "Religious
#' Nonmedical Nursing Personnel"; it is listed because the source matcher
#' excluded it.
#' @family clinician-type
#' @export
NONPHYSICIAN_TAXONOMY_PREFIXES <- c(
  "363A" = "Physician Assistant",
  "363L" = "Nurse Practitioner",
  "364S" = "Clinical Nurse Specialist",
  "367"  = "Nurse Anesthetist / Advanced Practice Midwife / Anesthesiologist Assistant",
  "176B" = "Midwife",
  "163W" = "Registered Nurse",
  "164W" = "Licensed Practical Nurse",
  "164X" = "Licensed Vocational Nurse",
  "374T" = "Religious Nonmedical Nursing Personnel")

#' Credential tokens that mark a non-physician (mid-level) clinician
#'
#' Upper-case tokens as [normalize_credential()] produces them. A
#' hyphenated board suffix is matched on its base too, so `"FNP-C"` and
#' `"WHNP-BC"` count through `FNP` and `WHNP`.
#' @family clinician-type
#' @export
MIDLEVEL_CREDENTIALS <- c(
  "CNM", "CM", "CPM", "LM", "NP", "FNP", "WHNP", "WHCNP", "PNP", "ANP",
  "AGNP", "ACNP", "PMHNP", "APRN", "ARNP", "APN", "CRNP", "CRNA", "CNS",
  "DNP", "MSN", "BSN", "RN", "LPN", "LVN", "PA", "PAC", "PA-C", "MSPAS")

# Physician degree token -> degree class. MBBS/MBCHB are the international
# equivalents of the MD and are licensed as allopathic physicians.
PHYSICIAN_DEGREE_TOKENS <- c(MD = "MD", MBBS = "MD", MBCHB = "MD", DO = "DO")

.credential_token_list <- function(x) {
  # "(formerly MD)" / "[MD]" is history, not a current credential
  x <- strip_parenthetical(gsub("\\[[^]]*\\]", " ", as.character(x)))
  # "M. D." is "M.D." with a stray space, not the initials M and D
  x <- gsub("\\b([A-Za-z])\\.\\s+(?=[A-Za-z]\\.)", "\\1.", x, perl = TRUE)
  norm <- normalize_credential(x)
  lapply(strsplit(norm, ", ", fixed = TRUE), function(t) t[nzchar(t)])
}

#' Physician degree named in a credential string
#'
#' Reads degree TOKENS only (a hyphenated token is read piece by piece, so
#' `"MD-PHD"` names an MD): `"MEDICAL DIRECTOR"` and `"OSTEOPATHIC"` name
#' no degree, and `"PHARMD"` is not an MD. Parenthesised text is dropped
#' first, so `"CNM, MSN (formerly MD)"` names none.
#'
#' shortcut: a glued string with no separator (`"MDPHD"`, `"MDJD"`) is one
#' unknown token and names no degree; add spellings if a source needs them.
#'
#' @param x character vector of credential strings (NPPES credential text,
#'   or the credential part of a roster name).
#' @return character vector: `"MD"`, `"DO"`, `"MD/DO"` when both appear, or
#'   `NA` when no physician degree is named.
#' @family clinician-type
#' @examples
#' physician_degree(c("M.D., FACOG", "D.O.", "MEDICAL DIRECTOR", "MBBS"))
#' @export
physician_degree <- function(x) {
  vapply(.credential_token_list(x), function(t) {
    t <- unlist(strsplit(t, "-", fixed = TRUE))  # "MD-PHD" names an MD
    deg <- unique(PHYSICIAN_DEGREE_TOKENS[t[t %in% names(PHYSICIAN_DEGREE_TOKENS)]])
    if (!length(deg)) NA_character_ else paste(sort(deg, decreasing = TRUE),
                                               collapse = "/")
  }, character(1), USE.NAMES = FALSE)
}

.credential_is_midlevel <- function(x) {
  vapply(.credential_token_list(x), function(t) {
    any(t %in% MIDLEVEL_CREDENTIALS | sub("-.*$", "", t) %in% MIDLEVEL_CREDENTIALS)
  }, logical(1), USE.NAMES = FALSE)
}

#' Is an NPPES record a physician? Three-valued.
#'
#' Decides from the taxonomy first and the credential text second:
#'
#' 1. Any code in [NONPHYSICIAN_TAXONOMY_PREFIXES] -> `FALSE`, even when the
#'    credential text says `"MD"` (the CNM-with-"MD" case).
#' 2. Otherwise, a physician code (NUCC grouping "Allopathic & Osteopathic
#'    Physicians", prefix `20`) -> `TRUE`, unless the credential is
#'    mid-level with no physician degree, which contradicts it -> `NA`.
#' 3. Otherwise, other codes present (dentist, pharmacist ...) -> `FALSE`.
#' 4. No usable codes: credential with a physician degree and no mid-level
#'    token -> `TRUE`; mid-level and no physician degree -> `FALSE`; both,
#'    or neither -> `NA`.
#'
#' Codes are read case-insensitively, with or without the trailing `X`.
#' A code without the NUCC shape (three digits, six alphanumerics, optional
#' `X`) is ignored, so a garbage taxonomy falls back to the credential.
#' The student code `390200000X` is ignored: it says the person is in
#' training, not which profession. Like [taxonomy_consistent()], the full
#' pipe-concatenated code string is read, never only the first code.
#'
#' @param taxonomy character vector of pipe-concatenated NUCC codes; `NA` or
#'   `""` when unknown.
#' @param credential character vector of credential strings, the same length
#'   as `taxonomy` or length 1; `NULL` to decide on taxonomy alone.
#' @return logical vector: `TRUE` physician, `FALSE` not a physician, `NA`
#'   no basis to decide or a contradiction to review.
#' @family clinician-type
#' @examples
#' is_physician_record(c("207V00000X", "367A00000X", ""), c("MD", "MD", "CNM"))
#' @export
is_physician_record <- function(taxonomy, credential = NULL) {
  taxonomy <- as.character(taxonomy)
  if (is.null(credential)) credential <- NA_character_
  if (!length(taxonomy) && length(credential) <= 1L) return(logical(0))
  n <- .nm_pair_len(taxonomy, credential, c("taxonomy", "credential"))
  taxonomy <- rep_len(taxonomy, n)
  credential <- rep_len(as.character(credential), n)
  has_md <- !is.na(physician_degree(credential))
  midlevel <- .credential_is_midlevel(credential)
  prefixes <- names(NONPHYSICIAN_TAXONOMY_PREFIXES)
  vapply(seq_len(n), function(i) {
    codes <- if (is.na(taxonomy[i])) character(0) else
      strsplit(taxonomy[i], "|", fixed = TRUE)[[1]]
    codes <- toupper(trimws(codes))
    # only NUCC-shaped codes count (trailing X optional); garbage decides nothing
    codes <- codes[grepl("^[0-9]{3}[0-9A-Z]{6}X?$", codes) &
                     !startsWith(codes, "390200000")]
    if (length(codes)) {
      if (any(outer(codes, prefixes, startsWith))) return(FALSE)
      if (any(startsWith(codes, "20"))) {
        return(if (midlevel[i] && !has_md[i]) NA else TRUE)
      }
      return(FALSE)
    }
    if (has_md[i] && !midlevel[i]) return(TRUE)
    if (midlevel[i] && !has_md[i]) return(FALSE)
    NA
  }, logical(1))
}
