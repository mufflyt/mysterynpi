# Refuse a join on an NPI column that is mostly broken

Call before joining on NPI. A join on a broken key does not fail: it
returns zero or few matches, which then reads as a linkage finding. This
stops the run instead, naming the counts and a few offending values.

## Usage

``` r
assert_npi_key(x, context, max_invalid = 0.05, raw = NULL)
```

## Arguments

- x:

  vector of NPIs, the key about to be joined on.

- context:

  single string naming the join, used in the error message.

- max_invalid:

  largest tolerated share of invalid non-missing values.

- raw:

  optional vector, the same length as \`x\`, holding the values before
  canonicalisation.

## Value

\`x\`, invisibly, when the key passes.

## Details

Two failures are checked:

\* More than \`max_invalid\` of the non-missing values fail
\[npi_luhn_ok()\] (ten digits, leading 1 or 2, Luhn over the \`80840\`
prefix). A Luhn check written without the prefix rejects every valid
NPI; this catches the key such a check produced, and any key with the
same symptom. \* Canonicalisation turned most values into \`NA\`: supply
\`raw\`, the column before cleaning, and the run stops when more than
half of its non-missing values are \`NA\` in \`x\`. A key that is
entirely \`NA\` stops the run whether or not \`raw\` is supplied.

\`NA\` values are not counted as invalid (a missing NPI is absence, not
a broken identifier), matching \[npi_luhn_ok()\].

## Examples

``` r
assert_npi_key(c("1234567893", NA), "roster to NPPES")
try(assert_npi_key(c("1234567890", "1234567891"), "roster to NPPES"))
#> Error : NPI key for roster to NPPES: 2 of 2 non-missing values (100.0%) are not valid NPIs (10 digits, Luhn with the 80840 prefix), above max_invalid = 0.05; e.g. 1234567890, 1234567891
```
