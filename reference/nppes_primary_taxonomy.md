# The primary taxonomy from the NPPES taxonomy slots

NPPES stores up to 15 taxonomy codes per NPI in \`Healthcare Provider
Taxonomy Code_1\` .. \`\_15\`, each with a \`Healthcare Provider Primary
Taxonomy Switch_1\` .. \`\_15\` of \`"Y"\`/\`"N"\`. Column names are
matched case-insensitively with any run of punctuation or spaces read as
\`\_\`, so \`healthcare_provider_taxonomy_code_1\` and
\`primary_taxonomy_switch_1\` are accepted too.

## Usage

``` r
nppes_primary_taxonomy(df, fallback = c("none", "first"))
```

## Arguments

- df:

  data frame of NPPES records.

- fallback:

  \`"none"\` or \`"first"\`.

## Value

character vector, one code per row, with attributes \`multiple_primary\`
(logical) and \`n_fallback\` (integer).

## Details

The code in the slot whose switch is \`"Y"\` is returned. When slots
name DIFFERENT codes as primary, the record is contradictory: \`NA\`,
flagged in \`attr(, "multiple_primary")\`. With no \`"Y"\`, \`fallback =
"none"\` returns \`NA\`; \`fallback = "first"\` returns slot 1 and
counts the rows that used it in \`attr(, "n_fallback")\`. The fallback
never resolves multiple primaries.

Pass the result to \[is_physician_record()\] to decide on the primary
taxonomy alone; that function reads every code it is given.

## Examples

``` r
df <- data.frame(`Healthcare Provider Taxonomy Code_1` = "363LW0102X",
                 `Healthcare Provider Primary Taxonomy Switch_1` = "N",
                 `Healthcare Provider Taxonomy Code_2` = "207V00000X",
                 `Healthcare Provider Primary Taxonomy Switch_2` = "Y",
                 check.names = FALSE)
nppes_primary_taxonomy(df)
#> [1] "207V00000X"
#> attr(,"multiple_primary")
#> [1] FALSE
#> attr(,"n_fallback")
#> [1] 0
```
