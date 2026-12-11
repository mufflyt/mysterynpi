# Reading a physician degree from credential text

## The problem

A physician cohort usually needs two facts from free-text credentials:
is this person an MD or a DO, and is that claim real. A matcher that
searched NPPES credential text for the word `MEDICAL` counted every
`"MEDICAL DIRECTOR"` as an MD. A matcher that searched the whole string
for `MD` counted `"CNM, MSN (formerly MD)"` as a current physician.

[`physician_degree()`](https://mufflyt.github.io/mysterynpi/reference/physician_degree.md)
reads degree **tokens** only. Periods join (`M.D.` is `MD`), commas,
spaces and slashes separate, and parenthesised text is dropped as
history before anything is read.

## Example

``` r

credentials <- c(
  "M.D., FACOG",            # MD plus a board fellowship
  "D.O.",                   # osteopathic
  "MD/DO",                  # both written
  "MBBS",                   # international MD equivalent
  "MEDICAL DIRECTOR",       # a job title, not a degree
  "PHARMD",                 # a pharmacist, not an MD
  "CNM, MSN (formerly MD)", # current credential is CNM
  NA)
data.frame(credential = credentials, degree = physician_degree(credentials))
#>               credential degree
#> 1            M.D., FACOG     MD
#> 2                   D.O.     DO
#> 3                  MD/DO  MD/DO
#> 4                   MBBS     MD
#> 5       MEDICAL DIRECTOR   <NA>
#> 6                 PHARMD   <NA>
#> 7 CNM, MSN (formerly MD)   <NA>
#> 8                   <NA>   <NA>
```

## Reading the output

- `"MD"` or `"DO"`: that degree token is present.
- `"MD/DO"`: both are present. Treat it as a record to review, not as
  either degree.
- `NA`: no physician degree token. This is not the same as “not a
  physician”: a blank credential field says nothing. Use
  [`is_physician_record()`](https://mufflyt.github.io/mysterynpi/reference/is_physician_record.md)
  to combine this with the NPPES taxonomy.

## Pitfalls

- Glued degree strings such as `"MDPHD"` (written without any separator)
  are one token and read as `NA`. Write `"MD, PHD"` or `"MD/PHD"`.
- An MD vs DO veto should only fire when **both** sides name a degree.
  `NA` on either side decides nothing.
- The function does not look at the name. `"Cindy Joslyn, MD"` carries
  its credential in the name string; split it off first (for example
  with
  [`parse_person()`](https://mufflyt.github.io/mysterynpi/reference/parse_person.md),
  which strips credential tokens) and pass only the credential part.
