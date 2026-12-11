ref <- read.csv(system.file("extdata", "synthetic_name_sex_reference.csv",
                            package = "mysterynpi", mustWork = TRUE),
                stringsAsFactors = FALSE)

test_that("the band assigns female, male, ambiguous; unknown names are NA", {
  r <- infer_sex_from_name(c("Zorvella", " quintar ", "MAPLEY", "Nobody", NA), ref)
  expect_identical(r$assigned, c("female", "male", "ambiguous", NA, NA))
  expect_identical(r$source, c("reference", "reference", "reference", NA, NA))
  expect_equal(r$probability_female[1], 950 / 960)
})

test_that("band bounds are inclusive and adjustable", {
  r <- infer_sex_from_name("Mapley", ref, band = c(0.2, 400 / 810))
  expect_identical(r$assigned, "female")
})

test_that("zero counts give NA, not NaN or a guess", {
  r <- infer_sex_from_name("Trelvi", ref)
  expect_identical(r$probability_female, NA_real_)
  expect_true(is.na(r$assigned) && is.na(r$source))
})

test_that("duplicate reference names are summed", {
  r <- infer_sex_from_name("Abc", data.frame(name = c("ABC", "abc"), n_female = c(10, 0),
                                             n_male = c(0, 10)))
  expect_equal(r$probability_female, 0.5)
})

test_that("no default name list: reference is required and validated", {
  expect_error(infer_sex_from_name("Zorvella"))
  expect_error(infer_sex_from_name("Zorvella", data.frame(name = "x")), "reference")
  expect_error(infer_sex_from_name("Zorvella", ref, band = c(0.8, 0.2)), "band")
  expect_error(infer_sex_from_name("Zorvella", ref, method = "guess"))
})

test_that("sex_waterfall takes NPPES, then board, then inference, recording source", {
  inf <- infer_sex_from_name(c("Quintar", "Quintar", "Zorvella", "Mapley"), ref)
  w <- sex_waterfall(c("F", NA, "U", NA), c("M", "female", NA, NA), inf)
  expect_identical(w$sex, c("F", "F", "F", NA))
  expect_identical(w$source, c("nppes", "board", "name_inference", NA))
})

test_that("sex_waterfall without inference never invents a value", {
  w <- sex_waterfall(c(NA, "X"), NULL, NULL)
  expect_identical(w$sex, c(NA_character_, NA))
  expect_error(sex_waterfall("F", c("F", "M")), "same length")
})
