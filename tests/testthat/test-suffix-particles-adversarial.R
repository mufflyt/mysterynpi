# Adversarial inputs for extract_suffix() (changed in this release: a suffix
# token carrying the "Last, First" comma keeps the comma) and the particle
# handling parse_person() relies on.

test_that("extract_suffix: punctuation and case variants", {
  x <- c("John Smith Jr", "John Smith Jr.", "John Smith JR", "john smith jr",
         "JOHN SMITH JR.", "John Smith, Jr.", "John Smith, Jr", "John Smith Sr",
         "John Smith Sr.", "John Smith II", "John Smith III", "John Smith IV",
         "John Smith 2nd", "John Smith 3rd", "John Smith 4th", "John Smith Junior",
         "John Smith Senior", "John Smith Jnr", "John Smith Snr")
  got <- extract_suffix(x)
  expect_identical(got$suffix,
                   c(rep("JR", 7), "SR", "SR", "II", "III", "IV", "II", "III",
                     "IV", "JR", "SR", "JR", "SR"))
  expect_identical(got$name,
                   c("John Smith", "John Smith", "John Smith", "john smith",
                     "JOHN SMITH", rep("John Smith", 14)))
})

test_that("extract_suffix: the Last SUFFIX, First shape keeps its comma", {
  x <- c("SMITH JR, JOHN", "Smith Jr., John", "smith jr, john",
         "SMITH III, JOHN A", "SMITH JR., JOHN, MD", "DE LA CRUZ JR, JUAN",
         "ST. JAMES II, MARY", "O'NEIL SR, PAT", "GARCIA-MARQUEZ JR, JOSE",
         "Smith, Jr., John", "Smith, Jr, John")
  got <- extract_suffix(x)
  expect_identical(got$name,
                   c("SMITH, JOHN", "Smith, John", "smith, john",
                     "SMITH, JOHN A", "SMITH, JOHN, MD", "DE LA CRUZ, JUAN",
                     "ST. JAMES, MARY", "O'NEIL, PAT", "GARCIA-MARQUEZ, JOSE",
                     "Smith, John", "Smith, John"))
  expect_identical(got$suffix,
                   c("JR", "JR", "JR", "III", "JR", "JR", "II", "SR", "JR",
                     "JR", "JR"))
})

test_that("extract_suffix: trailing suffix after Last, First", {
  got <- extract_suffix(c("SMITH, JOHN JR", "Smith, John, Jr.", "SMITH, JOHN III",
                          "Powell, Henry, Jr."))
  expect_identical(got$name, c("SMITH, JOHN", "Smith, John", "SMITH, JOHN",
                               "Powell, Henry"))
  expect_identical(got$suffix, c("JR", "JR", "III", "JR"))
})

test_that("extract_suffix: lead position is never a suffix", {
  got <- extract_suffix(c("Sr. Mary Josephine", "Jr", "II", "SR MARY SMITH"))
  expect_identical(got$suffix, rep(NA_character_, 4))
  expect_identical(got$name, c("Sr. Mary Josephine", "Jr", "II", "SR MARY SMITH"))
})

test_that("extract_suffix: lookalikes are not suffixes", {
  x <- c("Samuel V Anaya", "John Smith V", "John Junior Smith Jones",
         "John Smithjr", "John Smith Jr-Sr", "Ivan Smith", "Iva II-Smith")
  got <- extract_suffix(x)
  expect_identical(got$suffix, c(NA, NA, "JR", NA, NA, NA, NA))
  expect_identical(got$name[c(1, 2, 4)],
                   c("Samuel V Anaya", "John Smith V", "John Smithjr"))
})

test_that("extract_suffix: several suffixes, last wins, all removed", {
  got <- extract_suffix(c("John Smith Jr III", "John Smith Sr, Jr",
                          "John Smith Jr Jr"))
  expect_identical(got$suffix, c("III", "JR", "JR"))
  expect_identical(got$name, rep("John Smith", 3))
})

test_that("extract_suffix: unicode, accents, hyphens", {
  got <- extract_suffix(c("José García-Márquez Jr", "Zoë Ólafsdóttir III",
                          "Łukasz Wróbel, Jr.", "MÜLLER JR, JÜRGEN"))
  expect_identical(got$name, c("José García-Márquez", "Zoë Ólafsdóttir",
                               "Łukasz Wróbel", "MÜLLER, JÜRGEN"))
  expect_identical(got$suffix, c("JR", "III", "JR", "JR"))
})

test_that("extract_suffix: NA, empty, zero-length, factor, whitespace", {
  expect_identical(nrow(extract_suffix(character(0))), 0L)
  got <- extract_suffix(c(NA, "", "   ", ","))
  expect_identical(got$name, c(NA, "", "", ""))
  expect_identical(got$suffix, rep(NA_character_, 4))
  expect_identical(extract_suffix(factor("John Smith Jr"))$suffix, "JR")
  expect_identical(extract_suffix("  John   Smith    Jr  ")$name, "John Smith")
})

test_that("extract_suffix: long strings and duplicate rows", {
  long <- paste(c(rep("Ana", 3000), "Smith", "Jr"), collapse = " ")
  got <- extract_suffix(long)
  expect_identical(got$suffix, "JR")
  expect_identical(got$name, paste(c(rep("Ana", 3000), "Smith"), collapse = " "))
  dup <- extract_suffix(rep("SMITH JR, JOHN", 50))
  expect_identical(unique(dup$name), "SMITH, JOHN")
})

test_that("parse_person: Last SUFFIX, First no longer flips the name", {
  p <- parse_person(c("SMITH JR, JOHN", "DE LA CRUZ JR, JUAN",
                      "ST. JAMES II, MARY", "Smith Jr., John A."))
  expect_identical(p$last, c("SMITH", "DE LA CRUZ", "ST JAMES", "SMITH"))
  expect_identical(p$first, c("JOHN", "JUAN", "MARY", "JOHN"))
  expect_identical(p$suffix, c("JR", "JR", "II", "JR"))
})

test_that("parse_person: particles stay with the surname in every position", {
  p <- parse_person(c("Mary St. James", "mary st. james", "MARY ST JAMES",
                      "Juan de la Cruz", "JUAN DE LA CRUZ", "Ludwig van Beethoven",
                      "Otto von Bismarck", "Mary St. James Jr", "St. James, Mary",
                      "de la Cruz, Juan", "van Beethoven, Ludwig",
                      "Mary St. James, MD, FACOG", "Juan de la Cruz, MD"))
  expect_identical(p$last,
                   c("ST JAMES", "ST JAMES", "ST JAMES", "DE LA CRUZ",
                     "DE LA CRUZ", "VAN BEETHOVEN", "VON BISMARCK", "ST JAMES",
                     "ST JAMES", "DE LA CRUZ", "VAN BEETHOVEN", "ST JAMES",
                     "DE LA CRUZ"))
  expect_identical(p$first,
                   c("MARY", "MARY", "MARY", "JUAN", "JUAN", "LUDWIG", "OTTO",
                     "MARY", "MARY", "JUAN", "LUDWIG", "MARY", "JUAN"))
  expect_identical(p$suffix[8], "JR")
})

test_that("parse_person: surname_first particle runs", {
  p <- parse_person(c("DE LA CRUZ JUAN", "ST JAMES MARY", "VAN DER BERG ANNA"),
                    format = "surname_first")
  expect_identical(p$last, c("DE LA CRUZ", "ST JAMES", "VAN DER BERG"))
  expect_identical(p$first, c("JUAN", "MARY", "ANNA"))
})
