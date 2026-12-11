#' Audit a match result: score, ties, grade and NPI status per roster row
#'
#' Flattens a [match_npi()] result into one row per roster id with the
#' evidence a reviewer needs to judge each row: the match score, how many
#' rival candidates tied it, the post-match confidence grade from
#' [grade_npi_match_confidence()], and optionally the NPI's status on a
#' date.
#'
#' The audited candidate is the resolved NPI for a match, else the
#' strongest-ranked candidate (the one `match_npi()` took its review reason
#' from), else none. `match_score` is the integer level of that candidate's
#' `evidence_class` (higher is stronger). `rivals` counts the other
#' candidates for the same id at the same evidence class, middle rank and
#' attribute rank; `tie` is `TRUE` when `rivals > 0` or the row's reason is
#' an `ambiguous_` reason, and a tied row grades `ambiguous`. The grade uses query tier 1 when the candidate
#' was blocked on the exact given and surname key, else tier 2; state
#' evidence comes from the `state` attribute when `match_npi()` was given
#' one. Rows in `review` are graded as candidates; rows without a candidate
#' are `unmatched`.
#'
#' @param matches A result from [match_npi()].
#' @param date Optional date the `status` table describes; recorded in a
#'   `status_date` column. Requires `status`.
#' @param status Optional data frame with columns `npi` and `status`, one
#'   row per NPI, giving each NPI's status on `date`.
#' @return A data frame, one row per roster id, with columns `source_id`,
#'   `disposition`, `reason`, `npi` (resolved NPI or `NA`), `audited_npi`,
#'   `match_score`, `rivals`, `tie`, `match_grade` and, when `status` is
#'   supplied, `npi_status` and `status_date`.
#' @export
npi_match_audit <- function(matches, date = NULL, status = NULL) {
  parts <- c("matches", "review", "unmatched")
  if (!is.list(matches) || !all(c(parts, "candidates") %in% names(matches))) {
    stop("matches must be a match_npi() result", call. = FALSE)
  }
  rc <- matches$run_manifest$result_columns
  if (is.null(rc)) rc <- c(source_id = "source_id", npi = "npi", reason = "reason")
  rows <- do.call(rbind, lapply(parts, function(p) {
    x <- matches[[p]]
    data.frame(source_id = as.character(x[[rc[["source_id"]]]]),
               disposition = rep(p, nrow(x)),
               reason = as.character(x[[rc[["reason"]]]]),
               npi = as.character(x[[rc[["npi"]]]]),
               stringsAsFactors = FALSE)
  }))
  cand <- matches$candidates
  if (is.null(cand$attribute_rank)) cand$attribute_rank <- rep(0L, nrow(cand))
  n <- nrow(rows)
  pick <- rep(NA_integer_, n)
  rivals <- rep(0L, n)
  for (i in seq_len(n)) {
    r <- which(cand$source_id == rows$source_id[i])
    if (!length(r)) next
    key <- paste(as.integer(cand$evidence_class[r]), cand$middle_rank[r],
                 cand$attribute_rank[r])
    top <- r[order(-as.integer(cand$evidence_class[r]), -cand$middle_rank[r],
                   -cand$attribute_rank[r], cand$reason[r])][1L]
    if (!is.na(rows$npi[i])) top <- r[cand$npi[r] == rows$npi[i]][1L]
    pick[i] <- top
    rivals[i] <- sum(key == key[match(top, r)]) - 1L
  }
  has <- !is.na(pick)
  c1 <- cand[ifelse(has, pick, 1L), , drop = FALSE]
  rows$audited_npi <- ifelse(has, as.character(c1$npi), NA_character_)
  rows$match_score <- ifelse(has, as.integer(c1$evidence_class), NA_integer_)
  rows$rivals <- ifelse(has, rivals, NA_integer_)
  ambiguous <- grepl("^ambiguous_", rows$reason)
  rows$tie <- (has & rivals > 0L) | ambiguous
  grade <- rep("unmatched", n)
  if (any(has)) {
    g <- c1[has, , drop = FALSE]
    ev <- npi_match_evidence(g$roster_first, g$roster_last,
                             g$nppes_first, g$nppes_last)
    if (!is.null(g$state_evidence)) {
      ev$state_verdict <- ifelse(is.na(g$state_evidence), "uninformative",
                                 g$state_evidence)
    }
    tier <- ifelse(grepl("exact_given_surname", g$block_routes, fixed = TRUE),
                   1L, 2L)
    grade[has] <- grade_npi_match_confidence(ev, query_tier = tier,
                                             ambiguous = rows$tie[has])
  }
  rows$match_grade <- grade
  if (!is.null(date) && is.null(status)) {
    stop("date needs a status table with columns npi and status", call. = FALSE)
  }
  if (!is.null(status)) {
    # shortcut: caller supplies status already evaluated on `date`; switch to
    # npi_status_on() once PR #61 merges.
    if (!is.data.frame(status) || !all(c("npi", "status") %in% names(status))) {
      stop("status must be a data frame with columns npi and status", call. = FALSE)
    }
    if (anyDuplicated(status$npi)) {
      stop("status must have one row per npi", call. = FALSE)
    }
    rows$npi_status <- as.character(status$status)[
      match(rows$audited_npi, as.character(status$npi))]
    rows$status_date <- if (is.null(date)) rep(as.Date(NA), n) else
      rep(as.Date(date), n)
  }
  rownames(rows) <- NULL
  rows
}
