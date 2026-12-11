d <- function(x) as.Date(x)
npi <- "1234567893"

test_that("the four statuses", {
  expect_identical(npi_status_on(npi, d("2024-06-01"), d(NA), d(NA)), "active")
  expect_identical(npi_status_on(npi, d("2023-06-01"), d("2024-01-01"), d(NA)), "active")
  expect_identical(npi_status_on(npi, d("2024-06-01"), d("2024-01-01"), d(NA)), "deactivated")
  expect_identical(npi_status_on(npi, d("2024-06-01"), d("2024-01-01"), d("2024-03-01")),
                   "reactivated")
})

test_that("missing inputs are unknown, never active or retired", {
  s <- npi_status_on(c(NA, npi, "1234567890"), d(c("2024-06-01", NA, "2024-06-01")),
                     d(NA), d(NA))
  expect_identical(s, rep("unknown", 3))
  expect_false(any(npi_status_on(c(NA, npi), d(NA), d(NA), d(NA)) %in% c("active", "retired")))
})

test_that("reactivation after the evaluation date is still deactivated", {
  expect_identical(npi_status_on(npi, d("2024-02-01"), d("2024-01-01"), d("2024-03-01")),
                   "deactivated")
})

test_that("a reactivation before the latest deactivation does not reactivate", {
  expect_identical(npi_status_on(npi, d("2024-06-01"), d("2024-01-01"), d("2023-01-01")),
                   "deactivated")
})

test_that("reactivation without deactivation is inconsistent, so unknown", {
  expect_identical(npi_status_on(npi, d("2024-06-01"), d(NA), d("2024-03-01")), "unknown")
})

test_that("boundaries: deactivated on the day, reactivated on the day", {
  expect_identical(npi_status_on(npi, d("2024-01-01"), d("2024-01-01"), d(NA)), "deactivated")
  expect_identical(npi_status_on(npi, d("2024-03-01"), d("2024-01-01"), d("2024-03-01")),
                   "reactivated")
})

test_that("vectorised with recycling; zero length in, zero length out", {
  expect_identical(npi_status_on(npi, d(c("2023-01-01", "2025-01-01")), d("2024-01-01"), d(NA)),
                   c("active", "deactivated"))
  expect_identical(npi_status_on(character(), d(character()), d(NA), d(NA)), character())
})
