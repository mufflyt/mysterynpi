# Adversarial inputs for physician_degree(), is_physician_record() and the
# exported code lists (R/clinician_type.R). Every expectation pins a value.

# ---------------------------------------------------------------------------
# physician_degree(): degree tokens
# ---------------------------------------------------------------------------

test_that("physician_degree: punctuation variants of MD and DO", {
  x <- c("MD", "M.D.", "m.d.", "M. D.", "md", "Md", " MD ", "MD.", ".MD",
         "DO", "D.O.", "d.o.", "D. O.", "do")
  expect_identical(physician_degree(x), c(rep("MD", 9), rep("DO", 5)))
})

test_that("physician_degree: separators between tokens", {
  x <- c("MD, FACOG", "MD,FACOG", "MD;FACOG", "MD/PHD", "MD FACOG",
         "MD|MPH", "FACOG, MD", "PHD, MD, MPH", "MD\tFACS", "MD\nFACS")
  expect_identical(physician_degree(x), rep("MD", 10))
})

test_that("physician_degree: hyphenated tokens read their MD/DO piece", {
  expect_identical(physician_degree(c("MD-PHD", "DO-FACOOG", "MD-MPH")),
                   c("MD", "DO", "MD"))
})

test_that("physician_degree: international MD equivalents", {
  expect_identical(physician_degree(c("MBBS", "M.B.B.S.", "MBChB", "MB ChB",
                                      "mbbs, frcog")),
                   c("MD", "MD", "MD", NA, "MD"))
})

test_that("physician_degree: both degrees, in either order, read MD/DO", {
  expect_identical(physician_degree(c("MD/DO", "DO, MD", "D.O., M.D.",
                                      "MD DO MD")),
                   rep("MD/DO", 4))
})

test_that("physician_degree: words and lookalikes are not degrees", {
  x <- c("MEDICAL DIRECTOR", "MEDICAL", "medical doctor", "OSTEOPATHIC",
         "DOCTOR", "PHARMD", "PHARM.D.", "DMD", "DDS", "MDS", "EMD", "DOM",
         "DOCTOR OF MEDICINE", "MED", "MDPHD", "AMD", "OD", "DPM", "PSYD",
         "DNP", "PHD", "EDD", "DR", "M", "D")
  expect_identical(physician_degree(x), rep(NA_character_, length(x)))
})

test_that("physician_degree: parenthesised text is history", {
  x <- c("CNM, MSN (formerly MD)", "CNM (MD)", "(MD)", "MD (retired)",
         "DO (also MD)", "CNM [MD]")
  expect_identical(physician_degree(x),
                   c(NA, NA, NA, "MD", "DO", NA))
})

test_that("physician_degree: mid-level credentials name no degree", {
  x <- c("CNM", "NP", "FNP-C", "WHNP-BC", "PA-C", "CRNA", "RN, BSN", "APRN",
         "CNM, MSN", "DNP, CNM")
  expect_identical(physician_degree(x), rep(NA_character_, length(x)))
})

test_that("physician_degree: unicode and accents do not create a degree", {
  x <- c("MÉDICO", "Médecin", "Dr. méd.", "MÉD", "МД")
  expect_identical(physician_degree(x), rep(NA_character_, 5))
  # an accented neighbour does not hide a real MD token
  expect_identical(physician_degree(c("MD, Médica", "Doña, DO")), c("MD", "DO"))
})

test_that("physician_degree: NA, empty, zero-length, factor, numeric", {
  expect_identical(physician_degree(character(0)), character(0))
  expect_identical(physician_degree(NULL), character(0))
  expect_identical(physician_degree(c(NA, "", "   ", ",,,", "...")),
                   rep(NA_character_, 5))
  expect_identical(physician_degree(factor(c("MD", "DO", "CNM"))),
                   c("MD", "DO", NA))
  expect_identical(physician_degree(42), NA_character_)
})

test_that("physician_degree: long strings and duplicate rows", {
  long <- paste(rep("FACOG", 5000), collapse = ", ")
  expect_identical(physician_degree(c(long, paste(long, "MD"))), c(NA, "MD"))
  expect_identical(physician_degree(rep(c("MD", "DO", "RN"), 100)),
                   rep(c("MD", "DO", NA), 100))
})

test_that("physician_degree: output is unnamed and length-preserving", {
  out <- physician_degree(c(a = "MD", b = "DO"))
  expect_null(names(out))
  expect_length(out, 2L)
})

# ---------------------------------------------------------------------------
# is_physician_record(): taxonomy first
# ---------------------------------------------------------------------------

test_that("is_physician_record: every non-physician family excludes", {
  codes <- c("363A00000X", "363AM0700X", "363AS0400X", "363L00000X",
             "363LW0102X", "363LF0000X", "364S00000X", "367500000X",
             "367A00000X", "367H00000X", "176B00000X", "163W00000X",
             "163WW0101X", "164W00000X", "164X00000X", "374T00000X")
  expect_identical(is_physician_record(codes, "MD"), rep(FALSE, 16))
  expect_identical(is_physician_record(codes), rep(FALSE, 16))
})

test_that("is_physician_record: physician codes across the 20 grouping", {
  codes <- c("207V00000X", "207VX0201X", "207Q00000X", "207R00000X",
             "208D00000X", "2084P0800X", "208000000X", "202C00000X",
             "204E00000X")
  expect_identical(is_physician_record(codes), rep(TRUE, 9))
  expect_identical(is_physician_record(codes, "MD, FACOG"), rep(TRUE, 9))
})

test_that("is_physician_record: other professions are not physicians", {
  codes <- c("1223G0001X", "152W00000X", "183500000X", "225100000X",
             "111N00000X", "103T00000X", "122300000X")
  expect_identical(is_physician_record(codes, "DR"), rep(FALSE, 7))
  # an MD in the text does not rescue another profession's code
  expect_false(is_physician_record("1223G0001X", "MD"))
})

test_that("is_physician_record: trailing X, case and whitespace", {
  expect_identical(
    is_physician_record(c("207V00000", "367A00000", "207v00000x",
                          "367a00000x", "363l00000x", " 207V00000X ",
                          "207V00000X | 367A00000X")),
    c(TRUE, FALSE, TRUE, FALSE, FALSE, TRUE, FALSE))
})

test_that("is_physician_record: unknown or malformed codes fall back", {
  # not the NUCC shape -> ignored -> credential decides
  bad <- c("XYZ", "207V", "207V00000XX", "NOT A CODE", "0", "207V-00000X")
  expect_identical(is_physician_record(bad, "MD"), rep(TRUE, 6))
  expect_identical(is_physician_record(bad, "CNM"), rep(FALSE, 6))
  expect_identical(is_physician_record(bad), rep(NA, 6))
})

test_that("is_physician_record: multi-code strings read in full", {
  tx <- c("207V00000X|367A00000X", "367A00000X|207V00000X",
          "390200000X|207V00000X", "390200000X", "|207V00000X||",
          "207V00000X|1223G0001X", "1223G0001X|207V00000X",
          "390200000X|367A00000X", "|||")
  expect_identical(is_physician_record(tx),
                   c(FALSE, FALSE, TRUE, NA, TRUE, TRUE, TRUE, FALSE, NA))
})

test_that("is_physician_record: the CNM-with-MD family of cases", {
  tx <- c("367A00000X", "367A00000X", "367A00000X", "", "", "207V00000X",
          "207V00000X", "207V00000X")
  cr <- c("MD", "CNM, MD", "CNM, MSN (formerly MD)", "CNM, MSN (formerly MD)",
          "MD, CNM", "CNM", "CNM, MD", "MEDICAL DIRECTOR")
  expect_identical(is_physician_record(tx, cr),
                   c(FALSE, FALSE, FALSE, FALSE, NA, NA, TRUE, TRUE))
})

test_that("is_physician_record: credential alone, no taxonomy", {
  cr <- c("MD", "DO", "MBBS", "M.D., FACOG", "CNM", "NP-C", "FNP-C",
          "WHNP-BC", "PA-C", "PAC", "CRNA", "RN", "LPN", "MSN", "DNP",
          "MEDICAL DIRECTOR", "PHARMD", "PHD", "", NA, "MD, CNM", "DO, NP")
  expect_identical(
    is_physician_record(rep(NA_character_, length(cr)), cr),
    c(TRUE, TRUE, TRUE, TRUE, FALSE, FALSE, FALSE, FALSE, FALSE, FALSE,
      FALSE, FALSE, FALSE, FALSE, FALSE, NA, NA, NA, NA, NA, NA, NA))
})

test_that("is_physician_record: broadcasting and lengths", {
  expect_identical(is_physician_record(c("207V00000X", "367A00000X", ""), "MD"),
                   c(TRUE, FALSE, TRUE))
  expect_identical(is_physician_record("", c("MD", "CNM", NA)),
                   c(TRUE, FALSE, NA))
  expect_identical(is_physician_record(character(0)), logical(0))
  expect_identical(is_physician_record(character(0), "MD"), logical(0))
  expect_identical(is_physician_record(NA), NA)
  expect_identical(is_physician_record(NA, NA), NA)
  expect_error(is_physician_record(c("a", "b", "c"), c("MD", "DO")))
})

test_that("is_physician_record: factors, duplicates, long strings", {
  expect_identical(is_physician_record(factor(c("207V00000X", "367A00000X")),
                                       factor(c("MD", "MD"))),
                   c(TRUE, FALSE))
  expect_identical(is_physician_record(rep(c("207V00000X", "367A00000X"), 250)),
                   rep(c(TRUE, FALSE), 250))
  long <- paste(rep("207V00000X", 2000), collapse = "|")
  expect_true(is_physician_record(long))
  expect_false(is_physician_record(paste(long, "367A00000X", sep = "|")))
})

test_that("is_physician_record: output is a plain logical vector", {
  out <- is_physician_record(c(a = "207V00000X"), c(b = "MD"))
  expect_type(out, "logical")
  expect_null(names(out))
})

# ---------------------------------------------------------------------------
# The exported lists are pinned by value
# ---------------------------------------------------------------------------

test_that("NONPHYSICIAN_TAXONOMY_PREFIXES is pinned", {
  expect_identical(names(NONPHYSICIAN_TAXONOMY_PREFIXES),
                   c("363A", "363L", "364S", "367", "176B", "163W", "164W",
                     "164X", "374T"))
  # no prefix may swallow the physician grouping
  expect_false(any(startsWith("207V00000X", names(NONPHYSICIAN_TAXONOMY_PREFIXES))))
  expect_false(any(startsWith(names(NONPHYSICIAN_TAXONOMY_PREFIXES), "20")))
})

test_that("MIDLEVEL_CREDENTIALS holds no physician degree", {
  expect_false(any(c("MD", "DO", "MBBS", "MBCHB") %in% MIDLEVEL_CREDENTIALS))
  expect_true(all(c("CNM", "NP", "PA", "PA-C", "CRNA", "APRN", "WHNP", "RN")
                  %in% MIDLEVEL_CREDENTIALS))
  expect_identical(MIDLEVEL_CREDENTIALS, toupper(MIDLEVEL_CREDENTIALS))
  expect_false(anyDuplicated(MIDLEVEL_CREDENTIALS) > 0)
})
