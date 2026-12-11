# Adversarial tests for the direct-edge nickname rule, the given-conflict
# grading rule, and npi_match_audit(). Synthetic names and NPIs only.

dict <- get_nickname_dictionary()

test_that("nicknames that only share a formal name never corroborate", {
  siblings <- list(c("SANDY", "AL"), c("CHRIS", "TINA"), c("TERRY", "TESS"),
                   c("AL", "BERT"), c("SANDY", "ALEX"), c("BETH", "LIZ"),
                   c("RICK", "DICKY"), c("SANDY", "SANDRA_X"))
  for (p in siblings) {
    if (p[2] %in% NICKNAME_EDGES$name[NICKNAME_EDGES$nickname == p[1]] ||
        p[1] %in% NICKNAME_EDGES$name[NICKNAME_EDGES$nickname == p[2]]) next
    lab <- paste(p, collapse = "/")
    expect_identical(nickname_agreement(p[1], p[2]), "conflicts", label = lab)
    expect_false(are_nickname_equivalents(p[1], p[2], dict), label = lab)
    expect_identical(given_name_agreement(p[1], p[2])$verdict, "conflicts",
                     label = lab)
  }
})

test_that("CORPUS INVARIANT: every corroboration is exact, a direct edge, or the same formal set", {
  withr::local_seed(42)
  nk <- unique(NICKNAME_EDGES$nickname)
  a <- sample(nk, 3000, replace = TRUE)
  b <- sample(nk, 3000, replace = TRUE)
  edge <- paste(NICKNAME_EDGES$name, NICKNAME_EDGES$nickname)
  fo <- split(NICKNAME_EDGES$name, NICKNAME_EDGES$nickname)
  same_set <- mapply(function(x, y) {
    fx <- sort(unique(fo[[x]])); fy <- sort(unique(fo[[y]]))
    length(fx) > 0 && identical(fx, fy)
  }, a, b, USE.NAMES = FALSE)
  direct <- paste(a, b) %in% edge | paste(b, a) %in% edge | a == b | same_set
  v <- nickname_agreement(a, b)
  expect_true(all(v[!direct] == "conflicts" | nchar(a[!direct]) == 1L |
                    nchar(b[!direct]) == 1L))
  eq <- mapply(are_nickname_equivalents, a, b, MoreArgs = list(nickname_dict = dict))
  expect_identical(unname(eq), direct)
})

test_that("true pairs, both directions, still corroborate", {
  pairs <- list(c("BILL", "WILLIAM"), c("BOB", "ROBERT"), c("LIZ", "ELIZABETH"),
                c("AL", "ALBERT"), c("SANDY", "SANDRA"), c("RICK", "RICHARD"))
  for (p in pairs) {
    expect_identical(nickname_agreement(p, rev(p)), rep("corroborates", 2L))
    expect_true(are_nickname_equivalents(p[2], p[1], dict))
    expect_identical(given_name_agreement(p[1], p[2])$reason, "nickname")
  }
})

test_that("hostile inputs to the nickname rule", {
  expect_identical(nickname_agreement(NA_character_, "BOB"), "uninformative")
  expect_identical(nickname_agreement("", "BOB"), "uninformative")
  expect_identical(nickname_agreement(character(0), character(0)), character(0))
  expect_identical(nickname_agreement(factor("Bob"), factor("Robert")), "corroborates")
  expect_identical(nickname_agreement("XYZZY", "QWERTY"), "conflicts")
  expect_false(are_nickname_equivalents("XYZZY", "QWERTY", dict))
  expect_error(nickname_agreement(c("A", "B"), "B"), "same length")
})

grade1 <- function(rg, cg, rs = "CO", cs = "CO", tier = 1) {
  as.character(grade_npi_match_confidence(
    npi_match_evidence(rg, "Smith", cg, "Smith",
                       roster_state = rs, candidate_state = cs),
    query_tier = tier))
}

test_that("a conflicting given name grades low whatever else agrees", {
  expect_identical(grade1("Mary", "John"), "low")
  expect_identical(grade1("Mary", "John", tier = 2), "low")
  expect_identical(grade1("M", "John"), "low")
  expect_identical(grade1("Sandy", "Al"), "low")
  ev <- npi_match_evidence("Mary", "Smith", "John", "Smith",
                           roster_state = "CO", candidate_state = "CO",
                           roster_city = "Denver", candidate_city = "Denver")
  expect_identical(as.character(grade_npi_match_confidence(ev, query_tier = 1)), "low")
})

test_that("an initial caps at medium; exact still reaches high", {
  expect_identical(grade1("M", "Michael"), "medium")
  expect_identical(grade1("Michael", "M"), "medium")
  expect_identical(grade1("Michael", "Michael"), "high")
  expect_identical(grade1("Bill", "William"), "medium")
  expect_identical(grade1(NA, "Michael"), "medium")
  expect_identical(grade1(NA, "Michael", rs = NA), "low")
})

test_that("grade invariants over a grid: conflict is never above low, high is always exact", {
  g <- expand.grid(rg = c("Mary", "M", "John", NA, "Bill"),
                   cg = c("John", "Michael", "William", "Mary"),
                   rs = c("CO", NA), tier = c(1, 2, NA), stringsAsFactors = FALSE)
  ev <- npi_match_evidence(g$rg, rep("Smith", nrow(g)), g$cg, rep("Smith", nrow(g)),
                           roster_state = g$rs, candidate_state = rep("CO", nrow(g)))
  out <- grade_npi_match_confidence(ev, query_tier = g$tier)
  expect_true(all(out %in% NPI_MATCH_CONFIDENCE_LEVELS))
  expect_true(all(out[ev$given_verdict == "conflicts"] == "low"))
  expect_true(all(ev$given_reason[out == "high"] == "exact"))
  expect_identical(grade_npi_match_confidence(ev[0, ], query_tier = 1), character(0))
})

audit_fixture <- function() {
  v <- Filter(npi_luhn_ok, sprintf("10000000%02d", 0:99))[1:6]
  roster <- data.frame(id = c("a", "b", "c", "d", "e"),
                       first = c("John", "Mary", "Zed", "Al", "M"),
                       last = c("Smith", "Jones", "Nobody", "Lee", "Kay"),
                       st = c("CO", "CO", "CO", "NY", "CO"))
  nppes <- data.frame(npi = v, et = "1",
                      f = c("John", "Mary", "Mary", "Albert", "Alan", "Michael"),
                      l = c("Smith", "Jones", "Jones", "Lee", "Lee", "Kay"),
                      st = c("CO", "CO", "CO", "NY", "NY", "CO"))
  list(v = v, m = match_npi(roster, nppes, id = "id", given = "first",
                            surname = "last", npi = "npi", entity_type = "et",
                            nppes_given = "f", nppes_surname = "l",
                            attributes = list(state = c(roster = "st", nppes = "st"))))
}

test_that("npi_match_audit: one row per id, scores, ties and grades", {
  f <- audit_fixture()
  a <- npi_match_audit(f$m)
  expect_setequal(a$source_id, c("a", "b", "c", "d", "e"))
  expect_false(anyDuplicated(a$source_id) > 0)
  row <- function(id) a[a$source_id == id, ]
  expect_identical(row("a")$match_grade, "high")
  expect_false(row("a")$tie)
  expect_identical(row("e")$match_grade, "medium")
  expect_true(row("b")$tie)
  expect_identical(row("b")$rivals, 1L)
  expect_identical(row("b")$match_grade, "ambiguous")
  expect_identical(row("d")$match_grade, "ambiguous")
  expect_identical(row("c")$match_grade, "unmatched")
  expect_true(is.na(row("c")$match_score))
  expect_true(row("a")$match_score > row("e")$match_score)
  expect_identical(row("a")$audited_npi, row("a")$npi)
  expect_false("npi_status" %in% names(a))
})

test_that("npi_match_audit: status supplied by the caller", {
  f <- audit_fixture()
  st <- data.frame(npi = f$v[-1], status = "deactivated")
  a <- npi_match_audit(f$m, date = "2026-01-01", status = st)
  expect_true(is.na(a$npi_status[a$source_id == "a"]))
  expect_identical(a$npi_status[a$source_id == "e"], "deactivated")
  expect_true(all(a$status_date == as.Date("2026-01-01")))
  expect_error(npi_match_audit(f$m, date = "2026-01-01"), "status")
  expect_error(npi_match_audit(f$m, status = data.frame(x = 1)), "npi and status")
  expect_error(npi_match_audit(f$m, status = rbind(st, st)), "one row per npi")
})

test_that("npi_match_audit: hostile inputs", {
  expect_error(npi_match_audit(list()), "match_npi")
  expect_error(npi_match_audit(NULL), "match_npi")
  expect_error(npi_match_audit(data.frame(x = 1)), "match_npi")
})

test_that("spelling variants with the same formal names corroborate; partial overlap does not", {
  # ERIKA and ERICA stand only for FREDERICA: same person, different spelling.
  expect_identical(nickname_agreement("ERIKA", "ERICA"), "corroborates")
  # Partial overlap stays a conflict.
  expect_identical(nickname_agreement("SANDY", "AL"), "conflicts")
  expect_identical(nickname_agreement("CHRIS", "TINA"), "conflicts")
  expect_identical(nickname_agreement("TERRY", "TESS"), "conflicts")
  expect_identical(nickname_agreement("AL", "BERT"), "conflicts")
})
