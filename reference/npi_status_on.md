# NPI status on a date

Vectorised over all arguments (recycled to a common length). Returns one
of \`"active"\`, \`"deactivated"\`, \`"reactivated"\` or \`"unknown"\`.

## Usage

``` r
npi_status_on(npi, date, deactivation_date, reactivation_date)
```

## Arguments

- npi:

  character vector of NPIs.

- date:

  \`Date\` (or coercible) vector: the date to evaluate on.

- deactivation_date, reactivation_date:

  \`Date\` (or coercible) vectors from NPPES; \`NA\` where none is
  recorded.

## Value

character vector of statuses.

## Details

\* \`npi\` missing or failing \[npi_luhn_ok()\], or \`date\` missing:
\`"unknown"\`. A missing input never becomes \`"active"\`. \* No
deactivation date and no reactivation date: \`"active"\`. This reads
NPPES, where an active record carries a blank deactivation date. An NPI
that was not found in the registry is not an active one: set its \`npi\`
to \`NA\` before calling, or it will read as active. \* A reactivation
date without a deactivation date: \`"unknown"\` (inconsistent record).
\* \`date\` before the deactivation date: \`"active"\`. \* On or after
deactivation: \`"reactivated"\` when the reactivation date falls on or
after the deactivation and on or before \`date\`, otherwise
\`"deactivated"\`.

DEACTIVATION IS NOT RETIREMENT. NPPES deactivates an NPI for death,
fraud, a duplicate record or the provider's own request; a retired
physician usually keeps an active NPI. Nothing here returns
\`"retired"\`, and a \`"deactivated"\` status must not be reported as
one.

## Examples

``` r
npi_status_on("1234567893", as.Date("2024-06-01"),
              as.Date("2024-01-01"), as.Date("2024-03-01"))
#> [1] "reactivated"
```
