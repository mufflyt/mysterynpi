# =============================================================================
# Nickname equivalence: a vendored table, and the one-hop rule over it
# =============================================================================
#
# WHY A TABLE NOW SHIPS, WHEN THE README ONCE REFUSED ONE. The refusal was
# aimed at the DECISION -- whether BETH may stand for ELIZABETH in a given
# study, and which evidence class that pairing earns, is policy and stays with
# the caller. The TABLE is different: it is shared machinery, and every
# pipeline curating its own copy is how two pipelines quietly disagree about
# who matched whom. So the package vendors one table, versioned and pinned,
# and a rule with exactly one behaviour over it. Adopting the rule at all, and
# where its verdict ranks, remains the caller's claim.
#
# THE TABLE IS AN EDGE LIST, NOT EQUIVALENCE CLASSES, AND THAT IS LOAD-BEARING.
# AL is a recorded nickname of ALBERT and of ALEXANDER. Closing the relation
# transitively would therefore merge ALBERT with ALEXANDER -- two names that
# share nothing but a lazy abbreviation -- and every such hub nickname (AL,
# CHRIS, JJ) would weld whole families of distinct given names into one. The
# rule below never takes that step: two names corroborate only within one hop.
# =============================================================================

#' Formal-name / nickname edges, vendored from carltonnorthern/nicknames
#'
#' One row per recorded (formal name, nickname) pair, both sides uppercased
#' with periods removed. The relation is DIRECTIONAL: `name` is the formal
#' side, `nickname` the hypocorism. It is not closed transitively, and
#' [nickname_agreement()] deliberately never closes it (see the file header:
#' AL must not merge ALBERT with ALEXANDER).
#'
#' Vendored at a pinned commit by `data-raw/NICKNAME_EDGES.R`; updating the
#' pin is a code change, reviewed like one, because a row added here can move
#' a verdict from `"conflicts"` to `"corroborates"`.
#'
#' Every row carries a stable `edge_id` (`NAME>NICKNAME` -- content-derived,
#' so it survives reordering and insertion), and the table carries a
#' `version` attribute bumped on any edge change; [nickname_variants()]
#' stamps both onto every query it plans, so any fan-out a search performs
#' is attributable to one versioned row of this table.
#'
#' @format data.frame with columns `name`, `nickname`, `edge_id`; one row
#'   per edge. Attributes: `version` (the dictionary version string) and
#'   `checksum` (an integrity pin over the edge ids).
#' @source \url{https://github.com/carltonnorthern/nicknames} (Apache-2.0; the
#'   license text is installed as
#'   `system.file("nicknames-LICENSE", package = "mysterynpi")`).
"NICKNAME_EDGES"

#' Version of the governed nickname dictionary
#'
#' The one sanctioned way to learn the dictionary's version without reading the
#' dictionary. Consumers call this instead of touching `NICKNAME_EDGES`, so the
#' access-boundary invariant stays exact: only the canonical module's own
#' functions ever name the table.
#'
#' Every consumer that records nickname provenance needs this string, so it is
#' part of the public contract rather than an internal helper. It was defined
#' but unexported until 2026-09-08, which meant downstream repositories could
#' not stamp the dictionary version they had actually matched under without
#' reaching past the boundary the export exists to protect.
#'
#' @return `character(1)` version string, or `NA_character_` when the corpus
#'   carries no version attribute.
#' @examples
#' mysterynpi::nickname_dictionary_version()
#' @seealso [nickname_agreement()], [nickname_variants()]
#' @export
nickname_dictionary_version <- function() {
  v <- attr(mysterynpi::NICKNAME_EDGES, "version")
  if (is.null(v)) NA_character_ else v
}

#' Do two given-name tokens agree once recorded nicknames are admitted?
#'
#' THREE VERDICTS, SAME CONTRACT AS [middle_agreement()]. `"corroborates"`
#' when the tokens are equal, when one is a recorded nickname of the other,
#' or when both are recorded nicknames of a COMMON formal name (BOB and BOBBY
#' both stand for ROBERT). `"uninformative"` when either side holds no name.
#' `"conflicts"` otherwise: `ELISABETH`/`ELIZABETH` and `JANE`/`JOAN` conflict
#' here exactly as they would in [middle_agreement()].
#'
#' THIS IS NOT AN EDIT-DISTANCE RULE WEARING A TABLE. Admission requires a
#' RECORDED edge, never a distance computation -- but be clear-eyed about
#' what the corpus records: usage, as its curators found it, and usage
#' includes some spelling-adjacent pairs (`JULIA`/`JULIE` and `ANN`/`ANNE`
#' are recorded edges and corroborate here, where [middle_agreement()]
#' conflicts on them). A caller ranking this rule's verdict must rank it as
#' what it is -- "a published corpus says these names substitute" -- and a
#' study that finds an edge too loose should supply its own `edges`, which is
#' a reviewable data decision, not a code change.
#'
#' WHAT SHARING A NICKNAME DOES NOT DO. ALBERT and ALEXANDER both own the
#' nickname AL; they do not thereby corroborate each other. The lookup runs
#' from each token to the formal names it may stand for -- one hop, no
#' transitive closure -- so a hub nickname can never weld two distinct formal
#' names together. AL vs ALBERT corroborates; ALBERT vs ALEXANDER conflicts.
#' Nor do two NICKNAMES that share a formal name: SANDY and AL both stand for
#' ALEXANDER, yet SANDY vs AL conflicts, because SANDY is also SANDRA and AL
#' is also ALBERT. A direct recorded edge corroborates, and so do two
#' nicknames that stand for exactly the same formal names (ERIKA and ERICA).
#'
#' Each element should be ONE given-name token (e.g. one element of
#' [given_tokens()]). Inputs pass through [name_key()] plus period removal,
#' so `"k.c."` meets the table's `KC`.
#'
#' A SINGLE LETTER IS AN INITIAL, NOT A NICKNAME, and is compared as
#' [middle_agreement()] compares initials: `"J"` corroborates `"JAMES"` --
#' compatibility, never identity -- and conflicts with `"ROBERT"`. The table
#' is not consulted for it.
#'
#' @param a,b character vectors of given-name tokens, the same length.
#' @param na_action [character(1)] how to treat a missing value on either
#'   side: one of [NA_ACTIONS]. The default `"uninformative"` is the
#'   behaviour of every release before 0.10.0 -- absence decides nothing.
#'   `"warn"` does the same and says so once per call; `"error"` refuses to
#'   compare. Imputation is deliberately absent: an imputed name is a
#'   fabricated identity claim (srr G2.14a, G2.14b; G2.14c refused with
#'   reason in `R/missing_policy.R`).
#' @param edges the edge table; defaults to [NICKNAME_EDGES]. A caller with
#'   a study-specific table supplies it here and the rule's behaviour over it
#'   stays identical.
#' @return character: `"corroborates"`, `"conflicts"`, or `"uninformative"`.
#' @export
nickname_agreement <- function(a, b, edges = mysterynpi::NICKNAME_EDGES,
                               na_action = NA_ACTIONS) {
  na_action <- resolve_na_action(
    na_action, count_missing_values(a) + count_missing_values(b),
    "given name")
  if (length(a) != length(b)) {
    stop("a and b must be the same length", call. = FALSE)
  }
  for (nm in c("name", "nickname")) if (!nm %in% names(edges))
    stop("edges needs columns name and nickname", call. = FALSE)
  norm <- function(x) gsub("[.]", "", name_key(x))
  ka <- norm(a); kb <- norm(b)
  formals_of <- split(edges$name, edges$nickname)
  vapply(seq_along(ka), function(i) {
    x <- ka[i]; y <- kb[i]
    if (!has_name_information(x) || !has_name_information(y)) {
      return("uninformative")
    }
    if (x == y) return("corroborates")
    # A single letter is an initial, not a nickname, and is handled exactly
    # as middle_agreement() handles it: "J" corroborates "JAMES" -- weak,
    # compatible, never identifying -- and conflicts with "ROBERT". Before
    # this branch existed, "J" vs "JAMES" returned "conflicts", which read a
    # roster that records only initials as disagreeing with everyone
    # (github.com/mufflyt/mysterynpi#3, the initials residual).
    if (nchar(x) == 1L || nchar(y) == 1L) {
      return(if (substr(x, 1L, 1L) == substr(y, 1L, 1L)) "corroborates"
             else "conflicts")
    }
    # A direct recorded edge only: one side is a formal name the other is
    # listed as standing for. Two nicknames that merely share a formal name
    # (SANDY and AL both stand for ALEXANDER) do not corroborate.
    if (y %in% formals_of[[x]] || x %in% formals_of[[y]]) return("corroborates")
    # Two nicknames corroborate only when they stand for exactly the same
    # formal names (ERIKA and ERICA both stand only for FREDERICA). A partial
    # overlap is ambiguous: SANDY and AL share ALEXANDER, but SANDY is also
    # SANDRA and AL is also ALBERT.
    fx <- sort(unique(formals_of[[x]])); fy <- sort(unique(formals_of[[y]]))
    if (length(fx) && identical(fx, fy)) "corroborates" else "conflicts"
  }, character(1))
}
