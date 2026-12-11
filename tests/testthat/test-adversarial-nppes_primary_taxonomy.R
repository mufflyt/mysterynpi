nppes <- function(codes, switches, style = "nppes") {
  df <- as.data.frame(c(
    stats::setNames(as.list(codes), paste0(
      if (style == "nppes") "Healthcare Provider Taxonomy Code_" else "healthcare_provider_taxonomy_code_",
      seq_along(codes))),
    stats::setNames(as.list(switches), paste0(
      if (style == "nppes") "Healthcare Provider Primary Taxonomy Switch_" else "primary_taxonomy_switch_",
      seq_along(switches)))), check.names = FALSE, stringsAsFactors = FALSE)
  df
}

test_that("the Y slot wins, not slot 1", {
  df <- nppes(c("363LW0102X", "207V00000X"), c("N", "Y"))
  expect_identical(as.vector(nppes_primary_taxonomy(df)), "207V00000X")
})

test_that("lower-case and underscore column names are read", {
  df <- nppes(c("363LW0102X", "207V00000X"), c("N", "y"), style = "lower")
  expect_identical(as.vector(nppes_primary_taxonomy(df)), "207V00000X")
})

test_that("two different primaries: NA and flagged, even with fallback", {
  df <- nppes(c("363LW0102X", "207V00000X"), c("Y", "Y"))
  r <- nppes_primary_taxonomy(df, fallback = "first")
  expect_true(is.na(r))
  expect_true(attr(r, "multiple_primary"))
  expect_identical(attr(r, "n_fallback"), 0L)
})

test_that("the same code flagged twice is one primary", {
  df <- nppes(c("207V00000X", "207V00000X"), c("Y", "Y"))
  expect_identical(as.vector(nppes_primary_taxonomy(df)), "207V00000X")
})

test_that("no primary: NA by default, slot 1 with fallback = 'first', counted", {
  df <- rbind(nppes(c("363LW0102X", "207V00000X"), c("N", "N")),
              nppes(c("363LW0102X", "207V00000X"), c("N", "Y")))
  expect_true(is.na(nppes_primary_taxonomy(df)[1]))
  r <- nppes_primary_taxonomy(df, fallback = "first")
  expect_identical(as.vector(r), c("363LW0102X", "207V00000X"))
  expect_identical(attr(r, "n_fallback"), 1L)
})

test_that("a Y on a blank code is not a primary; NA switch is not Y", {
  df <- nppes(c("", "207V00000X"), c("Y", NA))
  expect_true(is.na(nppes_primary_taxonomy(df)))
})

test_that("slot 10 is not confused with slot 1", {
  codes <- c("363LW0102X", rep(NA, 8), "207V00000X")
  df <- nppes(codes, c(rep("N", 9), "Y"))
  expect_identical(as.vector(nppes_primary_taxonomy(df)), "207V00000X")
})

test_that("refuses input without taxonomy columns", {
  expect_error(nppes_primary_taxonomy(data.frame(x = 1)), "no taxonomy")
  expect_error(nppes_primary_taxonomy(list()), "data frame")
})

test_that("the primary feeds is_physician_record", {
  df <- nppes(c("207V00000X", "363LW0102X"), c("N", "Y"))
  expect_false(is_physician_record(nppes_primary_taxonomy(df)))
})
