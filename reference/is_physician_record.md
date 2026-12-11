# Is an NPPES record a physician? Three-valued.

Decides from the taxonomy first and the credential text second:

## Usage

``` r
is_physician_record(taxonomy, credential = NULL)
```

## Arguments

- taxonomy:

  character vector of pipe-concatenated NUCC codes; \`NA\` or \`""\`
  when unknown.

- credential:

  character vector of credential strings, the same length as
  \`taxonomy\` or length 1; \`NULL\` to decide on taxonomy alone.

## Value

logical vector: \`TRUE\` physician, \`FALSE\` not a physician, \`NA\` no
basis to decide or a contradiction to review.

## Details

1\. Any code in \[NONPHYSICIAN_TAXONOMY_PREFIXES\] -\> \`FALSE\`, even
when the credential text says \`"MD"\` (the CNM-with-"MD" case). 2.
Otherwise, a physician code (NUCC grouping "Allopathic & Osteopathic
Physicians", prefix \`20\`) -\> \`TRUE\`, unless the credential is
mid-level with no physician degree, which contradicts it -\> \`NA\`. 3.
Otherwise, other codes present (dentist, pharmacist ...) -\> \`FALSE\`.
4. No usable codes: credential with a physician degree and no mid-level
token -\> \`TRUE\`; mid-level and no physician degree -\> \`FALSE\`;
both, or neither -\> \`NA\`.

Codes are read case-insensitively, with or without the trailing \`X\`. A
code without the NUCC shape (three digits, six alphanumerics, optional
\`X\`) is ignored, so a garbage taxonomy falls back to the credential.
The student code \`390200000X\` is ignored: it says the person is in
training, not which profession. Like \[taxonomy_consistent()\], the full
pipe-concatenated code string is read, never only the first code.

## See also

Other clinician-type:
[`MIDLEVEL_CREDENTIALS`](https://mufflyt.github.io/mysterynpi/reference/MIDLEVEL_CREDENTIALS.md),
[`NONPHYSICIAN_TAXONOMY_PREFIXES`](https://mufflyt.github.io/mysterynpi/reference/NONPHYSICIAN_TAXONOMY_PREFIXES.md),
[`physician_degree()`](https://mufflyt.github.io/mysterynpi/reference/physician_degree.md)

## Examples

``` r
is_physician_record(c("207V00000X", "367A00000X", ""), c("MD", "MD", "CNM"))
#> [1]  TRUE FALSE FALSE
```
