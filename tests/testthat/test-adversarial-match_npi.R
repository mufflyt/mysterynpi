nppes <- data.frame(npi = c("1234567893", "1245319599", "1215930367"),
                    type = "1", first = c("Jane", "Jane", "Ola"),
                    last = c("Doe", "Doe", "Pemberly"))
run <- function(roster) match_npi(roster, nppes, id = "id", given = "first", surname = "last",
                                  npi = "npi", entity_type = "type",
                                  nppes_given = "first", nppes_surname = "last")
ids_out <- function(r) c(r$matches$id, r$review$id, r$unmatched$id)

test_that("one row per input id: tie, unique match, zero candidates", {
  roster <- data.frame(id = c("tie", "uniq", "none"), first = c("Jane", "Ola", "Zed"),
                       last = c("Doe", "Pemberly", "Quarry"))
  r <- run(roster)
  expect_setequal(ids_out(r), roster$id)
  expect_length(ids_out(r), 3L)
  expect_identical(r$review$id, "tie")
  expect_identical(r$unmatched$id, "none")
})

test_that("duplicate input ids are refused, not silently collapsed", {
  roster <- data.frame(id = c("a", "a"), first = "Jane", last = "Doe")
  expect_error(run(roster), "unique")
})

test_that("the internal guard catches a dropped or duplicated row", {
  p <- list(matches = data.frame(id = "a"), review = data.frame(id = "a"),
            unmatched = data.frame(id = character()))
  expect_error(mysterynpi:::.assert_one_row_per_id(p, c("a", "b"), "id"), "1 duplicated, 1 missing")
  p$review <- data.frame(id = "b")
  expect_true(mysterynpi:::.assert_one_row_per_id(p, c("a", "b"), "id"))
})
