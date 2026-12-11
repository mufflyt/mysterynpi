# Physician degree named in a credential string

Reads degree TOKENS only (a hyphenated token is read piece by piece, so
\`"MD-PHD"\` names an MD): \`"MEDICAL DIRECTOR"\` and \`"OSTEOPATHIC"\`
name no degree, and \`"PHARMD"\` is not an MD. Parenthesised text is
dropped first, so \`"CNM, MSN (formerly MD)"\` names none.

## Usage

``` r
physician_degree(x)
```

## Arguments

- x:

  character vector of credential strings (NPPES credential text, or the
  credential part of a roster name).

## Value

character vector: \`"MD"\`, \`"DO"\`, \`"MD/DO"\` when both appear, or
\`NA\` when no physician degree is named.

## Details

shortcut: a glued string with no separator (\`"MDPHD"\`, \`"MDJD"\`) is
one unknown token and names no degree; add spellings if a source needs
them.

## See also

Other clinician-type:
[`MIDLEVEL_CREDENTIALS`](https://mufflyt.github.io/mysterynpi/reference/MIDLEVEL_CREDENTIALS.md),
[`NONPHYSICIAN_TAXONOMY_PREFIXES`](https://mufflyt.github.io/mysterynpi/reference/NONPHYSICIAN_TAXONOMY_PREFIXES.md),
[`is_physician_record()`](https://mufflyt.github.io/mysterynpi/reference/is_physician_record.md)

## Examples

``` r
physician_degree(c("M.D., FACOG", "D.O.", "MEDICAL DIRECTOR", "MBBS"))
#> [1] "MD" "DO" NA   "MD"
```
