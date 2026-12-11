# Keeping mid-level clinicians out of a physician cohort

## The problem

An OB/GYN physician roster linked to NPPES let in a certified nurse
midwife. Her roster name ended in `", MD"`, so a credential check
passed, while NPPES enrolled her under taxonomy `367A00000X` (Advanced
Practice Midwife). The taxonomy is what NPPES enrols on; free-text
credentials are whatever someone typed.

[`is_physician_record()`](https://mufflyt.github.io/mysterynpi/reference/is_physician_record.md)
decides from the taxonomy first and the credential second, and answers
in three values so that “no basis to decide” never reads as a pass.

## The code lists

The non-physician taxonomy prefixes come from the NUCC Health Care
Provider Taxonomy code set, version 25.0:

``` r

NONPHYSICIAN_TAXONOMY_PREFIXES
#>                                                                         363A 
#>                                                        "Physician Assistant" 
#>                                                                         363L 
#>                                                         "Nurse Practitioner" 
#>                                                                         364S 
#>                                                  "Clinical Nurse Specialist" 
#>                                                                          367 
#> "Nurse Anesthetist / Advanced Practice Midwife / Anesthesiologist Assistant" 
#>                                                                         176B 
#>                                                                    "Midwife" 
#>                                                                         163W 
#>                                                           "Registered Nurse" 
#>                                                                         164W 
#>                                                   "Licensed Practical Nurse" 
#>                                                                         164X 
#>                                                  "Licensed Vocational Nurse" 
#>                                                                         374T 
#>                                     "Religious Nonmedical Nursing Personnel"
```

Credential tokens that mark a mid-level clinician:

``` r

MIDLEVEL_CREDENTIALS
#>  [1] "CNM"   "CM"    "CPM"   "LM"    "NP"    "FNP"   "WHNP"  "WHCNP" "PNP"  
#> [10] "ANP"   "AGNP"  "ACNP"  "PMHNP" "APRN"  "ARNP"  "APN"   "CRNP"  "CRNA" 
#> [19] "CNS"   "DNP"   "MSN"   "BSN"   "RN"    "LPN"   "LVN"   "PA"    "PAC"  
#> [28] "PA-C"  "MSPAS"
```

## Example

``` r

records <- data.frame(
  taxonomy = c("207V00000X", "367A00000X", "207V00000X|367A00000X",
               "390200000X|207V00000X", "1223G0001X", "", "", "",
               "207V00000X"),
  credential = c("MD", "MD", "MD", "DO", "DDS", "MD, FACOG", "WHNP-BC",
                 "MEDICAL DIRECTOR", "CNM"))
records$physician <- is_physician_record(records$taxonomy, records$credential)
records
#>                taxonomy       credential physician
#> 1            207V00000X               MD      TRUE
#> 2            367A00000X               MD     FALSE
#> 3 207V00000X|367A00000X               MD     FALSE
#> 4 390200000X|207V00000X               DO      TRUE
#> 5            1223G0001X              DDS     FALSE
#> 6                              MD, FACOG      TRUE
#> 7                                WHNP-BC     FALSE
#> 8                       MEDICAL DIRECTOR        NA
#> 9            207V00000X              CNM        NA
```

## Reading the output

- `TRUE`: a physician taxonomy (NUCC prefix `20`) with no contradiction,
  or, with no taxonomy, a physician degree and no mid-level credential.
- `FALSE`: any non-physician clinician code (it outranks an `"MD"` in
  the credential text), another profession’s code, or a mid-level
  credential with no physician degree when there is no taxonomy.
- `NA`: nothing to decide on, or a contradiction such as a physician
  code with a `"CNM"` credential. Send these to review; do not drop or
  keep them silently.

The whole pipe-separated code string is read. A residency code
(`390200000X`) is ignored, and a mid-level code anywhere in the string
excludes the record.

## Pitfalls

- Filter on `%in% TRUE`, not `==` or
  [`isTRUE()`](https://rdrr.io/r/base/Logic.html) on a vector: `NA` is a
  real answer.
- Codes that do not have the NUCC shape (nine characters plus an
  optional trailing `X`) are ignored, so a garbage taxonomy falls back
  to the credential.
- This is a profession screen, not a specialty classifier. Use
  [`taxonomy_consistent()`](https://mufflyt.github.io/mysterynpi/reference/taxonomy_consistent.md)
  to check a board specialty.
