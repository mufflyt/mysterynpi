# Probability that a first name is female, from a reference table

FOR DESCRIBING A COHORT, NEVER FOR LINKING RECORDS. The blocking rule
\[gender_agreement()\] accepts only recorded codes, and a name-based
guess must not be fed to it: it converts absence of evidence into a veto
(see the header of \`R/gender.R\`). Use this to estimate the sex
composition of a roster when no record states it, and report the
\`source\` column alongside.

## Usage

``` r
infer_sex_from_name(
  first_name,
  reference,
  method = "reference",
  band = c(0.2, 0.8)
)
```

## Arguments

- first_name:

  character vector of first names.

- reference:

  data frame with columns \`name\`, \`n_female\`, \`n_male\`. Names are
  matched after \`toupper(trimws())\`; duplicate names are summed.

- method:

  \`"reference"\`, the only method: look the name up in \`reference\`.

- band:

  length-2 numeric: probabilities strictly inside the band are
  \`"ambiguous"\`; at or below the lower bound \`"male"\`, at or above
  the upper bound \`"female"\`.

## Value

data frame with \`first_name\`, \`probability_female\`, \`assigned\`
(\`"female"\`, \`"male"\`, \`"ambiguous"\`, or \`NA\` when the name is
missing or not in the reference), and \`source\` (\`"reference"\` or
\`NA\`).

## Details

No name-frequency resource is bundled and none is assumed: \`reference\`
is required. Build it from a resource you can cite (for example SSA
first-name counts). \`inst/extdata/synthetic_name_sex_reference.csv\` is
a small synthetic table of invented names for examples and tests only.

## Examples

``` r
ref <- read.csv(system.file("extdata", "synthetic_name_sex_reference.csv",
                            package = "mysterynpi"))
infer_sex_from_name(c("Zorvella", "Quintar", "Mapley", "Nobody"), ref)
#>   first_name probability_female  assigned    source
#> 1   Zorvella         0.98958333    female reference
#> 2    Quintar         0.00621118      male reference
#> 3     Mapley         0.49382716 ambiguous reference
#> 4     Nobody                 NA      <NA>      <NA>
```
