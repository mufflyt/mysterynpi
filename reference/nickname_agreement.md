# Do two given-name tokens agree once recorded nicknames are admitted?

THREE VERDICTS, SAME CONTRACT AS \[middle_agreement()\].
\`"corroborates"\` when the tokens are equal, when one is a recorded
nickname of the other, or when both are recorded nicknames of a COMMON
formal name (BOB and BOBBY both stand for ROBERT). \`"uninformative"\`
when either side holds no name. \`"conflicts"\` otherwise:
\`ELISABETH\`/\`ELIZABETH\` and \`JANE\`/\`JOAN\` conflict here exactly
as they would in \[middle_agreement()\].

## Usage

``` r
nickname_agreement(
  a,
  b,
  edges = mysterynpi::NICKNAME_EDGES,
  na_action = NA_ACTIONS
)
```

## Arguments

- a, b:

  character vectors of given-name tokens, the same length.

- edges:

  the edge table; defaults to \[NICKNAME_EDGES\]. A caller with a
  study-specific table supplies it here and the rule's behaviour over it
  stays identical.

- na_action:

  \[character(1)\] how to treat a missing value on either side: one of
  \[NA_ACTIONS\]. The default \`"uninformative"\` is the behaviour of
  every release before 0.10.0 – absence decides nothing. \`"warn"\` does
  the same and says so once per call; \`"error"\` refuses to compare.
  Imputation is deliberately absent: an imputed name is a fabricated
  identity claim (srr G2.14a, G2.14b; G2.14c refused with reason in
  \`R/missing_policy.R\`).

## Value

character: \`"corroborates"\`, \`"conflicts"\`, or \`"uninformative"\`.

## Details

THIS IS NOT AN EDIT-DISTANCE RULE WEARING A TABLE. Admission requires a
RECORDED edge, never a distance computation – but be clear-eyed about
what the corpus records: usage, as its curators found it, and usage
includes some spelling-adjacent pairs (\`JULIA\`/\`JULIE\` and
\`ANN\`/\`ANNE\` are recorded edges and corroborate here, where
\[middle_agreement()\] conflicts on them). A caller ranking this rule's
verdict must rank it as what it is – "a published corpus says these
names substitute" – and a study that finds an edge too loose should
supply its own \`edges\`, which is a reviewable data decision, not a
code change.

WHAT SHARING A NICKNAME DOES NOT DO. ALBERT and ALEXANDER both own the
nickname AL; they do not thereby corroborate each other. The lookup runs
from each token to the formal names it may stand for – one hop, no
transitive closure – so a hub nickname can never weld two distinct
formal names together. AL vs ALBERT corroborates; ALBERT vs ALEXANDER
conflicts. Nor do two NICKNAMES that share a formal name: SANDY and AL
both stand for ALEXANDER, yet SANDY vs AL conflicts, because SANDY is
also SANDRA and AL is also ALBERT. A direct recorded edge corroborates,
and so do two nicknames that stand for exactly the same formal names
(ERIKA and ERICA).

Each element should be ONE given-name token (e.g. one element of
\[given_tokens()\]). Inputs pass through \[name_key()\] plus period
removal, so \`"k.c."\` meets the table's \`KC\`.

A SINGLE LETTER IS AN INITIAL, NOT A NICKNAME, and is compared as
\[middle_agreement()\] compares initials: \`"J"\` corroborates
\`"JAMES"\` – compatibility, never identity – and conflicts with
\`"ROBERT"\`. The table is not consulted for it.
