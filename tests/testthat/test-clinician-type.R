# Physician vs non-physician rules (R/clinician_type.R).

test_that("physician_degree reads degree tokens, not words", {
  expect_identical(physician_degree(c("MD, FACOG", "M.D.", "D.O.", "MD/DO")),
                   c("MD", "MD", "DO", "MD/DO"))
  # "MEDICAL" is a word, not an MD; PHARMD is not an MD either
  expect_identical(physician_degree(c("MEDICAL DIRECTOR", "MEDICAL", "PHARMD",
                                      "OSTEOPATHIC", "", NA)),
                   rep(NA_character_, 6))
  expect_identical(physician_degree(c("MBBS", "M.B.B.S.", "MBChB")), rep("MD", 3))
})

test_that("a parenthesised former credential is history, not a degree", {
  expect_identical(physician_degree("CNM, MSN (formerly MD)"), NA_character_)
  expect_false(is_physician_record("", "CNM, MSN (formerly MD)"))
})

test_that("NUCC codes are pinned by value", {
  expect_true(all(c("363A", "363L", "364S", "367", "176B", "163W", "164W",
                    "164X", "374T") %in% names(NONPHYSICIAN_TAXONOMY_PREFIXES)))
})

test_that("taxonomy decides physician vs midwife regardless of credential text", {
  expect_true(is_physician_record("207V00000X", "MD"))
  # the CNM-with-"MD" case: a 367A record is never a physician
  expect_false(is_physician_record("367A00000X", "MD"))
  expect_false(is_physician_record("367500000X", "MD"))   # CRNA
  expect_false(is_physician_record("363A00000X", "MD"))   # PA
  expect_false(is_physician_record("363LW0102X", NULL))   # NP, women's health
  # full string, not first code: a mid-level code later still excludes
  expect_false(is_physician_record("207V00000X|367A00000X", "MD"))
  # a residency code ahead of the physician code does not hide it
  expect_true(is_physician_record("390200000X|207V00000X", "DO"))
  # another profession entirely
  expect_false(is_physician_record("1223G0001X", "DDS"))
})

test_that("taxonomy outranks a word that only looks like a credential", {
  expect_true(is_physician_record("207V00000X", "MEDICAL DIRECTOR"))
  expect_true(is.na(is_physician_record("", "MEDICAL DIRECTOR")))
})

test_that("credential text decides when the taxonomy is missing", {
  got <- is_physician_record(c(NA, "", "", "", ""),
                             c("MD, FACOG", "CNM", "WHNP-BC", "MD, CNM", NA))
  expect_identical(got, c(TRUE, FALSE, FALSE, NA, NA))
})

test_that("a physician code contradicted by a mid-level credential is NA", {
  expect_true(is.na(is_physician_record("207V00000X", "CNM")))
})

test_that("is_physician_record broadcasts and refuses ragged lengths", {
  expect_identical(is_physician_record(c("207V00000X", "367A00000X")),
                   c(TRUE, FALSE))
  expect_identical(is_physician_record(character(0)), logical(0))
  expect_error(is_physician_record(c("a", "b", "c"), c("MD", "DO")))
})
