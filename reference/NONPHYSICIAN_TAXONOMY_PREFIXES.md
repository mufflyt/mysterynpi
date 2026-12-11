# NUCC taxonomy prefixes for non-physician clinicians

Named character vector: NUCC code prefix -\> NUCC classification. A
record carrying any code that starts with one of these is a
non-physician clinician for \[is_physician_record()\], whatever its
credential text says.

## Usage

``` r
NONPHYSICIAN_TAXONOMY_PREFIXES
```

## Details

Source: NUCC Health Care Provider Taxonomy code set, version 25.0
(\`nucc_taxonomy_250.csv\`, \<https://www.nucc.org/\>), checked
2026-12-09. \`367\` covers the whole NUCC "367" family under "Physician
Assistants & Advanced Practice Nursing Providers": \`367500000X\` Nurse
Anesthetist, Certified Registered; \`367A00000X\` Advanced Practice
Midwife; \`367H00000X\` Anesthesiologist Assistant. \`374T00000X\` is
"Religious Nonmedical Nursing Personnel"; it is listed because the
source matcher excluded it.

## See also

Other clinician-type:
[`MIDLEVEL_CREDENTIALS`](https://mufflyt.github.io/mysterynpi/reference/MIDLEVEL_CREDENTIALS.md),
[`is_physician_record()`](https://mufflyt.github.io/mysterynpi/reference/is_physician_record.md),
[`physician_degree()`](https://mufflyt.github.io/mysterynpi/reference/physician_degree.md)
