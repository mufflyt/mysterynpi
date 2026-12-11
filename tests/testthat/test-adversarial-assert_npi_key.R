# Synthetic Luhn-valid NPIs: the check digit over the 80840 prefix.
.syn_npi <- function(body9) {
  vapply(body9, function(b) {
    for (d in 0:9) if (isTRUE(npi_luhn_ok(paste0(b, d)))) return(paste0(b, d))
  }, character(1), USE.NAMES = FALSE)
}
good <- c("1234567893", .syn_npi(sprintf("1%08d", 1:19)))

test_that("a clean key passes and is returned", {
  expect_identical(assert_npi_key(good, "t"), good)
  expect_silent(assert_npi_key(c(good, NA), "t"))
})

test_that("the real bug: a Luhn check without the 80840 prefix rejects every valid NPI", {
  # obgyns R/retirement_controller_pure.R validate_npi_luhn(), reproduced:
  # Luhn over the 10 digits alone, with no 80840 prefix.
  no_prefix_luhn <- function(npi) {
    vapply(npi, function(s) {
      d <- as.numeric(strsplit(s, "")[[1]])
      ev <- d[c(TRUE, FALSE)] * 2
      (sum(d[c(FALSE, TRUE)]) + sum(ev %% 10 + ev %/% 10)) %% 10 == 0
    }, logical(1), USE.NAMES = FALSE)
  }
  expect_false(any(no_prefix_luhn(good)))
  # the pipeline then blanked every NPI its check rejected
  canon <- ifelse(no_prefix_luhn(good), good, NA_character_)
  expect_error(assert_npi_key(canon, "roster to NPPES", raw = good),
               "canonicalisation turned 20 of 20")
  expect_error(assert_npi_key(canon, "roster to NPPES"), "all 20 values are NA")
})

test_that("zero-padding with sprintf('%010s') blanks the key and is caught", {
  canon <- sprintf("%010s", c("234567893", "123456789"))
  expect_error(assert_npi_key(canon, "pad", max_invalid = 0.05), "2 of 2")
})

test_that("invalid share above max_invalid errors with counts and examples", {
  x <- c(good[1:9], "1234567890")
  expect_error(assert_npi_key(x, "join A"), "1 of 10 .*10.0%.*1234567890")
  expect_silent(assert_npi_key(x, "join A", max_invalid = 0.1))
})

test_that("NA is absence, not invalidity", {
  expect_silent(assert_npi_key(c(good[1], NA, NA, NA), "t"))
})

test_that("numeric NPIs are not broken by scientific notation", {
  expect_silent(assert_npi_key(as.numeric(good), "t"))
})

test_that("wrong-length and leading-digit failures count as invalid", {
  expect_error(assert_npi_key(c("123456789", "12345678931", "0234567893"), "t"), "3 of 3")
})

test_that("bad arguments are refused", {
  expect_error(assert_npi_key(good, NA), "context")
  expect_error(assert_npi_key(good, "t", max_invalid = 2), "max_invalid")
  expect_error(assert_npi_key(good, "t", raw = good[1]), "same length")
})

test_that("a numeric NPI with trailing zeros is not read as 1.16e+09", {
  expect_identical(as.character(1160000000), "1.16e+09")
  expect_identical(assert_npi_key(1160000000, "t"), "1160000000")
})
