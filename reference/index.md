# Package index

## Join keys

Keys where absence is never read as a value.

- [`name_key()`](https://mufflyt.github.io/mysterynpi/reference/name_key.md)
  : Canonical name join key: transliterated, upper-cased,
  whitespace-collapsed.
- [`blank_na()`](https://mufflyt.github.io/mysterynpi/reference/blank_na.md)
  : Normalised key with absence rendered as \`""\`, for use as a join
  key.
- [`has_name_information()`](https://mufflyt.github.io/mysterynpi/reference/has_name_information.md)
  : Does this field carry identity information?
- [`first_initial()`](https://mufflyt.github.io/mysterynpi/reference/first_initial.md)
  : First initial of a normalised name, or \`NA\` when there is no name.
- [`strip_parenthetical()`](https://mufflyt.github.io/mysterynpi/reference/strip_parenthetical.md)
  : Strip parenthesised alternate names, keeping word-internal brackets.
- [`split_given()`](https://mufflyt.github.io/mysterynpi/reference/split_given.md)
  : Split a fused given-name field into given name and trailing middle
  tokens.
- [`compact_name_key()`](https://mufflyt.github.io/mysterynpi/reference/compact_name_key.md)
  : Letters-only compact key for equality joins
- [`phrase_key()`](https://mufflyt.github.io/mysterynpi/reference/phrase_key.md)
  : Phrase join key: fold, apostrophes closed, punctuation demoted to
  separator
- [`blocking_key()`](https://mufflyt.github.io/mysterynpi/reference/blocking_key.md)
  : Canonical blocking key, by named mode
- [`blocking_spec()`](https://mufflyt.github.io/mysterynpi/reference/blocking_spec.md)
  : Define one governed blocking specification
- [`blocking_key_info()`](https://mufflyt.github.io/mysterynpi/reference/blocking_key_info.md)
  : Canonical blocking key with auditable metadata
- [`blocking_keys()`](https://mufflyt.github.io/mysterynpi/reference/blocking_keys.md)
  : Generate several governed blocking keys per record
- [`surname_key_variants()`](https://mufflyt.github.io/mysterynpi/reference/surname_key_variants.md)
  : Both equality-join key variants of a surname

## The normalisation surface

Drop-in replacements for the pipelines this was extracted from.

- [`normalize_string()`](https://mufflyt.github.io/mysterynpi/reference/normalize_string.md)
  : Normalise a string: transliterate, upper-case, trim
- [`normalize_name_columns()`](https://mufflyt.github.io/mysterynpi/reference/normalize_name_columns.md)
  : Add normalised copies of named columns to a data frame
- [`normalize_physician_names()`](https://mufflyt.github.io/mysterynpi/reference/normalize_physician_names.md)
  : Normalise the first/middle/last columns of a provider table
- [`sql_npi_name()`](https://mufflyt.github.io/mysterynpi/reference/sql_npi_name.md)
  : SQL expression normalising a name column the same way R does
- [`sql_name_clean()`](https://mufflyt.github.io/mysterynpi/reference/sql_name_clean.md)
  : SQL: normalise a name column for matching (DuckDB/RE2)
- [`sql_name_compact()`](https://mufflyt.github.io/mysterynpi/reference/sql_name_compact.md)
  : SQL: letters-only compact join key (DuckDB/RE2)
- [`sql_middle_initial_guard()`](https://mufflyt.github.io/mysterynpi/reference/sql_middle_initial_guard.md)
  : SQL: middle initials must not contradict (absence is never
  contradiction)
- [`sql_strip_parenthetical()`](https://mufflyt.github.io/mysterynpi/reference/sql_strip_parenthetical.md)
  : SQL: strip parenthesised alternate names (DuckDB/RE2)
- [`sql_first_initial()`](https://mufflyt.github.io/mysterynpi/reference/sql_first_initial.md)
  : SQL: first initial of a name column (DuckDB/RE2)
- [`sql_quote_literal()`](https://mufflyt.github.io/mysterynpi/reference/sql_quote_literal.md)
  : SQL: a character value as a DuckDB SQL string literal
- [`needs_normalization()`](https://mufflyt.github.io/mysterynpi/reference/needs_normalization.md)
  : Would normalising this vector change it?
- [`extract_first_initial()`](https://mufflyt.github.io/mysterynpi/reference/extract_first_initial.md)
  : First initial of a name, punctuation and accents removed
- [`strip_name_noise()`](https://mufflyt.github.io/mysterynpi/reference/strip_name_noise.md)
  : Strip credential and title TOKENS from a personal-name string
- [`NAME_NOISE`](https://mufflyt.github.io/mysterynpi/reference/NAME_NOISE.md)
  : Credential and title tokens seen in provider directories.
- [`SURNAME_CREDENTIAL_COLLISIONS`](https://mufflyt.github.io/mysterynpi/reference/SURNAME_CREDENTIAL_COLLISIONS.md)
  : \`NAME_NOISE\` tokens that are ALSO common real surnames.

## Parsing and tokens

- [`parse_person()`](https://mufflyt.github.io/mysterynpi/reference/parse_person.md)
  : Parse a free-text person name into given, middle and surname
- [`middle_tokens()`](https://mufflyt.github.io/mysterynpi/reference/middle_tokens.md)
  : Middle-name tokens, initials INCLUDED.
- [`given_tokens()`](https://mufflyt.github.io/mysterynpi/reference/given_tokens.md)
  : Given-name tokens of length \>= 2, initials EXCLUDED.
- [`surname_tokens()`](https://mufflyt.github.io/mysterynpi/reference/surname_tokens.md)
  : Split a normalised surname into its components.
- [`name_matching_primitives`](https://mufflyt.github.io/mysterynpi/reference/name_matching_primitives.md)
  : Canonical person-name matching primitives
- [`name_surname_components()`](https://mufflyt.github.io/mysterynpi/reference/name_surname_components.md)
  : Split a surname into comparable whole components
- [`name_given_tokens()`](https://mufflyt.github.io/mysterynpi/reference/name_given_tokens.md)
  : Full given-name tokens, initials excluded
- [`name_leading_given()`](https://mufflyt.github.io/mysterynpi/reference/name_leading_given.md)
  : The leading given name, initials retained
- [`name_given_match_position()`](https://mufflyt.github.io/mysterynpi/reference/name_given_match_position.md)
  : Which positions matched, under \`any_token\`
- [`name_surname_match_type()`](https://mufflyt.github.io/mysterynpi/reference/name_surname_match_type.md)
  : How two surnames correspond, as an evidence type
- [`names_have_compatible_surname()`](https://mufflyt.github.io/mysterynpi/reference/names_have_compatible_surname.md)
  : Do two surnames describe the same family name?
- [`names_have_compatible_given()`](https://mufflyt.github.io/mysterynpi/reference/names_have_compatible_given.md)
  : Are two given names compatible?
- [`NAME_SURNAME_PARTICLES`](https://mufflyt.github.io/mysterynpi/reference/NAME_SURNAME_PARTICLES.md)
  : Surname particles
- [`surname_token_table()`](https://mufflyt.github.io/mysterynpi/reference/surname_token_table.md)
  : Surname components as a long (id, token) data frame
- [`extract_suffix()`](https://mufflyt.github.io/mysterynpi/reference/extract_suffix.md)
  : Pull the generational suffix out of a raw name string, keeping both
  parts
- [`SURNAME_PARTICLES`](https://mufflyt.github.io/mysterynpi/reference/SURNAME_PARTICLES.md)
  : Surname particles that are naming convention, not identity.
- [`MIN_SURNAME_TOKEN`](https://mufflyt.github.io/mysterynpi/reference/MIN_SURNAME_TOKEN.md)
  : Minimum surname token length.

## Agreement rules

Three verdicts; “uninformative” is load-bearing and is not agreement.

- [`middle_agreement()`](https://mufflyt.github.io/mysterynpi/reference/middle_agreement.md)
  : Compare two middle names as TOKEN SETS, never by position.
- [`person_matches()`](https://mufflyt.github.io/mysterynpi/reference/person_matches.md)
  : Do two parsed people share a surname AND at least one full
  given-name token?
- [`gender_agreement()`](https://mufflyt.github.io/mysterynpi/reference/gender_agreement.md)
  : Do two recorded genders agree, disagree, or decide nothing?
- [`normalize_gender()`](https://mufflyt.github.io/mysterynpi/reference/normalize_gender.md)
  : Normalise recorded gender codes to \`"M"\`, \`"F"\`, or \`NA\`
- [`infer_sex_from_name()`](https://mufflyt.github.io/mysterynpi/reference/infer_sex_from_name.md)
  : Probability that a first name is female, from a reference table
- [`sex_waterfall()`](https://mufflyt.github.io/mysterynpi/reference/sex_waterfall.md)
  : Sex from the best available source, recording which one
- [`nickname_agreement()`](https://mufflyt.github.io/mysterynpi/reference/nickname_agreement.md)
  : Do two given-name tokens agree once recorded nicknames are admitted?
- [`given_name_agreement()`](https://mufflyt.github.io/mysterynpi/reference/given_name_agreement.md)
  : Categorical given-name agreement: verdict plus named reason
- [`assert_given_name_agreement_contract()`](https://mufflyt.github.io/mysterynpi/reference/assert_given_name_agreement_contract.md)
  : Assert the given-name agreement contract
- [`nickname_dictionary_version()`](https://mufflyt.github.io/mysterynpi/reference/nickname_dictionary_version.md)
  : Version of the governed nickname dictionary
- [`NICKNAME_EDGES`](https://mufflyt.github.io/mysterynpi/reference/NICKNAME_EDGES.md)
  : Formal-name / nickname edges, vendored from
  carltonnorthern/nicknames
- [`suffix_agreement()`](https://mufflyt.github.io/mysterynpi/reference/suffix_agreement.md)
  : Do two recorded generational suffixes agree, disagree, or decide
  nothing?
- [`normalize_suffix()`](https://mufflyt.github.io/mysterynpi/reference/normalize_suffix.md)
  : Normalise a recorded generational suffix to
  \`JR\`/\`SR\`/\`II\`/\`III\`/\`IV\`, or \`NA\`
- [`license_agreement()`](https://mufflyt.github.io/mysterynpi/reference/license_agreement.md)
  : Do two recorded licenses corroborate? (This rule cannot veto.)
- [`normalize_license()`](https://mufflyt.github.io/mysterynpi/reference/normalize_license.md)
  : Normalise a recorded license number for comparison
- [`license_anatomy()`](https://mufflyt.github.io/mysterynpi/reference/license_anatomy.md)
  : Decompose a license number into prefix, digits, and suffix
- [`license_conformance()`](https://mufflyt.github.io/mysterynpi/reference/license_conformance.md)
  : Does each license fit the shape its state's board actually issues?
- [`normalize_license_status()`](https://mufflyt.github.io/mysterynpi/reference/normalize_license_status.md)
  : Normalise recorded board license statuses to their exit classes
- [`LICENSE_STATUS_LEVELS`](https://mufflyt.github.io/mysterynpi/reference/LICENSE_STATUS_LEVELS.md)
  : The status vocabulary: recorded board spellings and their classes
- [`license_status_audit()`](https://mufflyt.github.io/mysterynpi/reference/license_status_audit.md)
  : The mapping that was applied, per source, as a document
- [`surname_agreement()`](https://mufflyt.github.io/mysterynpi/reference/surname_agreement.md)
  : Do two surnames agree, disagree, or decide nothing?
- [`surname_rarity()`](https://mufflyt.github.io/mysterynpi/reference/surname_rarity.md)
  : How common is this surname? Census facts, for ordered-class
  refinement
- [`graduation_year_agreement()`](https://mufflyt.github.io/mysterynpi/reference/graduation_year_agreement.md)
  : Does a graduation year agree with a credentialing year?
- [`graduation_year_band()`](https://mufflyt.github.io/mysterynpi/reference/graduation_year_band.md)
  : Which band does a graduation year fall in, relative to a
  credentialing year?
- [`GRADUATION_YEAR_BANDS`](https://mufflyt.github.io/mysterynpi/reference/GRADUATION_YEAR_BANDS.md)
  : Calibrated bands for \[graduation_year_agreement()\].
- [`taxonomy_consistent()`](https://mufflyt.github.io/mysterynpi/reference/taxonomy_consistent.md)
  : Is a record's taxonomy consistent with a board specialty?
  Three-valued.
- [`taxonomy_allowlist_consistent()`](https://mufflyt.github.io/mysterynpi/reference/taxonomy_allowlist_consistent.md)
  : Test taxonomy codes against a specialty allowlist
- [`taxonomy_tiebreak_rank()`](https://mufflyt.github.io/mysterynpi/reference/taxonomy_tiebreak_rank.md)
  : Tie-break rank from a three-valued consistency verdict
- [`taxonomy_family_pattern()`](https://mufflyt.github.io/mysterynpi/reference/taxonomy_family_pattern.md)
  : Expected taxonomy pattern for a board specialty, or \`NA\`
- [`TAXONOMY_FAMILY_PATTERNS`](https://mufflyt.github.io/mysterynpi/reference/TAXONOMY_FAMILY_PATTERNS.md)
  : NUCC family patterns for board specialties (identity screen only)

## Nickname dictionary (deterministic table reads)

The fenced exception; extracted from isochrones, quirks pinned.

- [`create_nickname_dictionary()`](https://mufflyt.github.io/mysterynpi/reference/create_nickname_dictionary.md)
  : The nickname dictionary, derived from the one corpus
- [`get_nickname_dictionary()`](https://mufflyt.github.io/mysterynpi/reference/get_nickname_dictionary.md)
  : Cached access to the nickname dictionary
- [`get_canonical_name()`](https://mufflyt.github.io/mysterynpi/reference/get_canonical_name.md)
  : Resolve a name, possibly a nickname, to a canonical formal form
- [`are_nickname_equivalents()`](https://mufflyt.github.io/mysterynpi/reference/are_nickname_equivalents.md)
  : Are two names one-hop equivalent under the corpus?
- [`get_nicknames_for_name()`](https://mufflyt.github.io/mysterynpi/reference/get_nicknames_for_name.md)
  : All recorded nicknames for a formal name

## Clerical review

A blinded, class-stratified sample, and the precision it buys.

- [`clerical_sample()`](https://mufflyt.github.io/mysterynpi/reference/clerical_sample.md)
  : Draw a blinded, class-stratified sample of candidate pairs for
  review
- [`clerical_precision()`](https://mufflyt.github.io/mysterynpi/reference/clerical_precision.md)
  : Per-class precision from a completed clerical review

## Ordered classes and the one-to-one constraint

- [`collapse_candidates()`](https://mufflyt.github.io/mysterynpi/reference/collapse_candidates.md)
  : Collapse candidates to one row per (id, candidate), keeping the
  strongest class
- [`pool_stats()`](https://mufflyt.github.io/mysterynpi/reference/pool_stats.md)
  : Per-person pool statistics
- [`resolve_best_class()`](https://mufflyt.github.io/mysterynpi/reference/resolve_best_class.md)
  : Resolve people whose strongest class holds exactly one candidate
- [`resolve_ordered_classes()`](https://mufflyt.github.io/mysterynpi/reference/resolve_ordered_classes.md)
  : Ordered-class resolution end to end
- [`resolve_one_to_one()`](https://mufflyt.github.io/mysterynpi/reference/resolve_one_to_one.md)
  : Resolve a ranked candidate table to an unambiguous one-to-one
  linkage
- [`count_rivals()`](https://mufflyt.github.io/mysterynpi/reference/count_rivals.md)
  : Count RIVAL ids: alternative claimants who are a different PERSON
- [`award_contested()`](https://mufflyt.github.io/mysterynpi/reference/award_contested.md)
  : Award a contested candidate, or refuse to
- [`duplicate_differences()`](https://mufflyt.github.io/mysterynpi/reference/duplicate_differences.md)
  : Which columns differ between rows that share a key?
- [`ledgered_join()`](https://mufflyt.github.io/mysterynpi/reference/ledgered_join.md)
  : Join with the cardinality declared, verified, and ledgered
- [`join_ledger_entry()`](https://mufflyt.github.io/mysterynpi/reference/join_ledger_entry.md)
  : The accounting for one join, from its inputs and its output

## Evaluation corpora

Vendored and authored data; licenses in inst/COPYRIGHTS.

- [`ROSTER_BENCHMARK`](https://mufflyt.github.io/mysterynpi/reference/ROSTER_BENCHMARK.md)
  : A labeled, fully synthetic roster-to-registry matching benchmark
- [`WINKLER_CENSUS`](https://mufflyt.github.io/mysterynpi/reference/WINKLER_CENSUS.md)
  : Winkler's synthetic census pairs, via the SecondString project
- [`SURNAME_FREQUENCIES`](https://mufflyt.github.io/mysterynpi/reference/SURNAME_FREQUENCIES.md)
  : The 1,000 most frequent U.S. surnames, Census 2010

## End-to-end NPPES matching

A roster to NPIs in one call, from a data frame or a read-only DuckDB
table.

- [`match_npi()`](https://mufflyt.github.io/mysterynpi/reference/match_npi.md)
  : Match a source roster against user-provided NPPES data
- [`MATCH_NPI_ATTRIBUTES`](https://mufflyt.github.io/mysterynpi/reference/MATCH_NPI_ATTRIBUTES.md)
  : Attributes match_npi() can block or corroborate on
- [`npi_match_evidence()`](https://mufflyt.github.io/mysterynpi/reference/npi_match_evidence.md)
  : Build canonical evidence fields for post-match grading
- [`grade_npi_match_confidence()`](https://mufflyt.github.io/mysterynpi/reference/grade_npi_match_confidence.md)
  : Grade the confidence of an accepted NPI candidate
- [`npi_match_audit()`](https://mufflyt.github.io/mysterynpi/reference/npi_match_audit.md)
  : Audit a match result: score, ties, grade and NPI status per roster
  row
- [`NPI_MATCH_CONFIDENCE_LEVELS`](https://mufflyt.github.io/mysterynpi/reference/NPI_MATCH_CONFIDENCE_LEVELS.md)
  : Confidence labels for an accepted NPI match

## Physician vs non-physician clinician

Profession screen from NUCC taxonomy and credential degree tokens.

- [`physician_degree()`](https://mufflyt.github.io/mysterynpi/reference/physician_degree.md)
  : Physician degree named in a credential string
- [`is_physician_record()`](https://mufflyt.github.io/mysterynpi/reference/is_physician_record.md)
  : Is an NPPES record a physician? Three-valued.
- [`NONPHYSICIAN_TAXONOMY_PREFIXES`](https://mufflyt.github.io/mysterynpi/reference/NONPHYSICIAN_TAXONOMY_PREFIXES.md)
  : NUCC taxonomy prefixes for non-physician clinicians
- [`MIDLEVEL_CREDENTIALS`](https://mufflyt.github.io/mysterynpi/reference/MIDLEVEL_CREDENTIALS.md)
  : Credential tokens that mark a non-physician (mid-level) clinician
- [`nppes_primary_taxonomy()`](https://mufflyt.github.io/mysterynpi/reference/nppes_primary_taxonomy.md)
  : The primary taxonomy from the NPPES taxonomy slots

## NPI

- [`npi_luhn_ok()`](https://mufflyt.github.io/mysterynpi/reference/npi_luhn_ok.md)
  : Is this a structurally valid NPI?
- [`assert_npi_key()`](https://mufflyt.github.io/mysterynpi/reference/assert_npi_key.md)
  : Refuse a join on an NPI column that is mostly broken
- [`npi_status_on()`](https://mufflyt.github.io/mysterynpi/reference/npi_status_on.md)
  : NPI status on a date
- [`npi_corroborate()`](https://mufflyt.github.io/mysterynpi/reference/npi_corroborate.md)
  : Corroborate candidate NPIs against a registry snapshot
- [`ORG_NOISE`](https://mufflyt.github.io/mysterynpi/reference/ORG_NOISE.md)
  : Corporate-form and generic-descriptor tokens in organization names.
- [`org_name_matches_person()`](https://mufflyt.github.io/mysterynpi/reference/org_name_matches_person.md)
  : Does an organization name carry a person's identity?
- [`strip_med_suffix()`](https://mufflyt.github.io/mysterynpi/reference/strip_med_suffix.md)
  : The institution in a CMS medical-school name
- [`MEDICAL_UNIT_PATTERNS`](https://mufflyt.github.io/mysterynpi/reference/MEDICAL_UNIT_PATTERNS.md)
  : Medical-school unit phrases, longest first
- [`normalize_credential()`](https://mufflyt.github.io/mysterynpi/reference/normalize_credential.md)
  : Normalise a provider credential string
- [`npi_search()`](https://mufflyt.github.io/mysterynpi/reference/npi_search.md)
  : Search the NPPES registry for providers
- [`parse_npi_search()`](https://mufflyt.github.io/mysterynpi/reference/parse_npi_search.md)
  : Parse an NPPES API response into one row per provider
- [`parse_npi_licenses()`](https://mufflyt.github.io/mysterynpi/reference/parse_npi_licenses.md)
  : The licenses inside an NPPES response, one row per (NPI, license)
- [`nickname_variants()`](https://mufflyt.github.io/mysterynpi/reference/nickname_variants.md)
  : The one route from an input first name to additional queried names
- [`NICKNAME_POLICY`](https://mufflyt.github.io/mysterynpi/reference/NICKNAME_POLICY.md)
  : The locked nickname policy and its governing evidence
- [`assert_nickname_policy()`](https://mufflyt.github.io/mysterynpi/reference/assert_nickname_policy.md)
  : Fail closed: no nickname-only candidate may be auto-accepted
- [`SOURCE_CLASSES`](https://mufflyt.github.io/mysterynpi/reference/SOURCE_CLASSES.md)
  : The governed source-class registry

## Contracts

Assertions a caller runs in its own suite.

- [`assert_middle_agreement_contract()`](https://mufflyt.github.io/mysterynpi/reference/assert_middle_agreement_contract.md)
  : Assert that middle-name agreement still behaves as this caller
  relies on.
- [`assert_gender_agreement_contract()`](https://mufflyt.github.io/mysterynpi/reference/assert_gender_agreement_contract.md)
  : Assert that gender blocking still behaves as this caller relies on.
- [`assert_nickname_agreement_contract()`](https://mufflyt.github.io/mysterynpi/reference/assert_nickname_agreement_contract.md)
  : Assert that nickname agreement still behaves as this caller relies
  on.
- [`assert_suffix_agreement_contract()`](https://mufflyt.github.io/mysterynpi/reference/assert_suffix_agreement_contract.md)
  : Assert that suffix agreement still behaves as this caller relies on.
- [`assert_license_agreement_contract()`](https://mufflyt.github.io/mysterynpi/reference/assert_license_agreement_contract.md)
  : Assert that license agreement still behaves as this caller relies
  on.
- [`assert_surname_agreement_contract()`](https://mufflyt.github.io/mysterynpi/reference/assert_surname_agreement_contract.md)
  : Assert that surname agreement still behaves as this caller relies
  on.
- [`assert_license_status_contract()`](https://mufflyt.github.io/mysterynpi/reference/assert_license_status_contract.md)
  : Assert that license-status normalisation still refuses the 4x
  inflation.
- [`assert_org_name_matches_person_contract()`](https://mufflyt.github.io/mysterynpi/reference/assert_org_name_matches_person_contract.md)
  : Assert that the person/organization name bridge still behaves as
  relied on.

## Missing and undefined values

The policy every agreement rule applies, selectable since 0.10.0 with
the previous behaviour as its default. Imputation is deliberately
absent: an imputed name is a fabricated identity claim.

- [`NA_ACTIONS`](https://mufflyt.github.io/mysterynpi/reference/NA_ACTIONS.md)
  : Missing-data policies accepted across the agreement rules
- [`resolve_na_action()`](https://mufflyt.github.io/mysterynpi/reference/resolve_na_action.md)
  : Resolve and apply a missing-data policy
- [`count_missing_values()`](https://mufflyt.github.io/mysterynpi/reference/count_missing_values.md)
  : Count the missing values in a character or list input
- [`is_undefined_number()`](https://mufflyt.github.io/mysterynpi/reference/is_undefined_number.md)
  : Is this value undefined rather than merely missing?
- [`finite_or_na()`](https://mufflyt.github.io/mysterynpi/reference/finite_or_na.md)
  : Replace undefined numbers with NA

## Input structures

The shapes a caller may pass, and the diagnostics emitted when a
conversion loses something. One place decides input shape, so the entry
points stop each making their own partial version of it.

- [`as_linkage_table()`](https://mufflyt.github.io/mysterynpi/reference/as_linkage_table.md)
  : Coerce any tabular input to a plain data frame, loudly
- [`read_name_column()`](https://mufflyt.github.io/mysterynpi/reference/read_name_column.md)
  : Read one column as character, announcing any loss
- [`reject_list_columns()`](https://mufflyt.github.io/mysterynpi/reference/reject_list_columns.md)
  : Refuse list columns, with the reason
- [`drop_vector_attributes()`](https://mufflyt.github.io/mysterynpi/reference/drop_vector_attributes.md)
  : Strip attributes from one-dimensional input
- [`check_scalar()`](https://mufflyt.github.io/mysterynpi/reference/check_scalar.md)
  : Assert that an argument is a single value
- [`affirm_unique_index()`](https://mufflyt.github.io/mysterynpi/reference/affirm_unique_index.md)
  : Affirm that an index column is unique

## The match result

match_npi() returns an object with methods rather than a bare list. The
class is additive: the same five elements under the same names, so every
existing caller keeps working.

- [`new_npi_match_result()`](https://mufflyt.github.io/mysterynpi/reference/new_npi_match_result.md)
  : Give a match result its class
- [`print(`*`<npi_match_result>`*`)`](https://mufflyt.github.io/mysterynpi/reference/print.npi_match_result.md)
  : Print a match result
- [`format(`*`<npi_match_result>`*`)`](https://mufflyt.github.io/mysterynpi/reference/format.npi_match_result.md)
  : Format a match result for printing
- [`summary(`*`<npi_match_result>`*`)`](https://mufflyt.github.io/mysterynpi/reference/summary.npi_match_result.md)
  : Standardised statistics from a match result
- [`print(`*`<summary.npi_match_result>`*`)`](https://mufflyt.github.io/mysterynpi/reference/print.summary.npi_match_result.md)
  : Print a match-result summary
- [`nobs(`*`<npi_match_result>`*`)`](https://mufflyt.github.io/mysterynpi/reference/nobs.npi_match_result.md)
  : Number of roster rows a match result was built from

## Benchmark and comparison

The reference evaluation that vignette(“roster-benchmark”) narrates, as
callable functions, plus the head-to-head against the edit-distance
matcher these rules reject.

- [`benchmark_axes()`](https://mufflyt.github.io/mysterynpi/reference/benchmark_axes.md)
  : The six agreement axes for a benchmark-shaped table
- [`benchmark_decisions()`](https://mufflyt.github.io/mysterynpi/reference/benchmark_decisions.md)
  : The accept / review / reject decision for benchmark pairs
- [`benchmark_comparison()`](https://mufflyt.github.io/mysterynpi/reference/benchmark_comparison.md)
  : Evaluate the agreement rules against the shipped benchmark
