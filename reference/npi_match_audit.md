# Audit a match result: score, ties, grade and NPI status per roster row

Flattens a \[match_npi()\] result into one row per roster id with the
evidence a reviewer needs to judge each row: the match score, how many
rival candidates tied it, the post-match confidence grade from
\[grade_npi_match_confidence()\], and optionally the NPI's status on a
date.

## Usage

``` r
npi_match_audit(matches, date = NULL, status = NULL)
```

## Arguments

- matches:

  A result from \[match_npi()\].

- date:

  Optional date the \`status\` table describes; recorded in a
  \`status_date\` column. Requires \`status\`.

- status:

  Optional data frame with columns \`npi\` and \`status\`, one row per
  NPI, giving each NPI's status on \`date\`.

## Value

A data frame, one row per roster id, with columns \`source_id\`,
\`disposition\`, \`reason\`, \`npi\` (resolved NPI or \`NA\`),
\`audited_npi\`, \`match_score\`, \`rivals\`, \`tie\`, \`match_grade\`
and, when \`status\` is supplied, \`npi_status\` and \`status_date\`.

## Details

The audited candidate is the resolved NPI for a match, else the
strongest-ranked candidate (the one \`match_npi()\` took its review
reason from), else none. \`match_score\` is the integer level of that
candidate's \`evidence_class\` (higher is stronger). \`rivals\` counts
the other candidates for the same id at the same evidence class, middle
rank and attribute rank; \`tie\` is \`TRUE\` when \`rivals \> 0\` or the
row's reason is an \`ambiguous\_\` reason, and a tied row grades
\`ambiguous\`. The grade uses query tier 1 when the candidate was
blocked on the exact given and surname key, else tier 2; state evidence
comes from the \`state\` attribute when \`match_npi()\` was given one.
Rows in \`review\` are graded as candidates; rows without a candidate
are \`unmatched\`.
