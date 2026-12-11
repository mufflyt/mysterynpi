# Sex from the best available source, recording which one

Takes the NPPES recorded code first, then board data, then name
inference, per row. Recorded codes go through \[normalize_gender()\]; an
inferred \`"ambiguous"\` or \`NA\` decides nothing. The \`source\`
column says which source decided each row, so inferred values can be
reported separately and kept out of \[gender_agreement()\].

## Usage

``` r
sex_waterfall(nppes_sex = NULL, board_sex = NULL, inferred = NULL)
```

## Arguments

- nppes_sex, board_sex:

  recorded sex codes (any encoding \[normalize_gender()\] accepts), or
  \`NULL\` when the source is absent.

- inferred:

  output of \[infer_sex_from_name()\], or \`NULL\`.

## Value

data frame with \`sex\` (\`"F"\`, \`"M"\`, \`NA\`) and \`source\`
(\`"nppes"\`, \`"board"\`, \`"name_inference"\`, \`NA\`).

## Examples

``` r
sex_waterfall(c("F", NA, NA), c(NA, "Male", NA),
              data.frame(assigned = c("male", "female", "ambiguous")))
#>    sex source
#> 1    F  nppes
#> 2    M  board
#> 3 <NA>   <NA>
```
