# Credential tokens that mark a non-physician (mid-level) clinician

Upper-case tokens as \[normalize_credential()\] produces them. A
hyphenated board suffix is matched on its base too, so \`"FNP-C"\` and
\`"WHNP-BC"\` count through \`FNP\` and \`WHNP\`.

## Usage

``` r
MIDLEVEL_CREDENTIALS
```

## See also

Other clinician-type:
[`NONPHYSICIAN_TAXONOMY_PREFIXES`](https://mufflyt.github.io/mysterynpi/reference/NONPHYSICIAN_TAXONOMY_PREFIXES.md),
[`is_physician_record()`](https://mufflyt.github.io/mysterynpi/reference/is_physician_record.md),
[`physician_degree()`](https://mufflyt.github.io/mysterynpi/reference/physician_degree.md)
