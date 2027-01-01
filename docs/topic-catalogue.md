# Topic catalogue review

Reviewed on 2026-10-18, then replenished on 2026-12-08 and 2027-01-01 against
the official Perl release notes and versioned documentation. `data/topics.json`
is the active queue, not publication history. The catalogue has 113 topics;
as of 1 January, 82 are covered and 31 remain, enough through 1 February.
Keep the existing IDs when changing the ordering or improving the notes.

## Runtime and release metadata

Each entry records `introduced`, `stable_since`, `perl_version`, `status`,
`reference_url`, `release_notes_url`, aliases and factual notes. Introduction
means the first production release containing the capability, which may have
been experimental then. Stability is a separate milestone. For the builtin
topics, the capability is specifically the builtin function, rather than older
equivalents from modules such as Scalar::Util or POSIX. For `autodie` and
`parent`, introduction means inclusion in the Perl core distribution in 5.10.1;
both modules were available from CPAN earlier. Other topics about improvements
to existing facilities identify the specific new behaviour, not the age of the
whole facility. The January core-library additions use the first production Perl
release bundling the named API as their introduction/stability milestone, not
the earlier CPAN release. This includes new functions in existing modules:
`List::Util` itself is older than its `uniqstr`, `reductions`, `zip` and `mesh`
functions. Module versions were checked with `Module::CoreList` and the
versioned reference documentation as well as the perldeltas.

Existing topics and older additions use the `perl:5.36` example runner. Newer
additions use `perl:5.44`. The generator itself still runs on Perl 5.36+. A
topic's test version must cover its stability milestone, and its documentation
links must be pinned to that version. The selected container is checked before
the first API request; the writer, reviewer, required version declaration and
example runner all receive the same version. New posts record and display the
tested version and link to the perldelta used for review. Existing posts keep
their original examples and requirements.

Perl 5.44 version bundles check for ASCII source by default. Put `use utf8;` or
`use source::encoding 'utf8';` on its own line before the first line containing
non-ASCII source. The container test deliberately covers this boundary.

## Release notes used

The 5.44 notes were checked online; older perldeltas were also read from the
official POD installed with Perl. Every catalogue entry links to the relevant
versioned perldelta, usually the release that made the feature stable.

| Release | Additions or review findings |
| --- | --- |
| [5.44](https://perldoc.perl.org/5.44.0/perldelta) | Unicode 17 properties; named parameters, aliased multi-variable loops and enhanced `/xx` remain experimental. |
| [5.42](https://perldoc.perl.org/5.44.0/perl5420delta) | Source encoding, logical xor assignment and lexical method invocation. |
| [5.40](https://perldoc.perl.org/5.44.0/perl5400delta) | Stable try/catch, multi-variable iteration and selected builtins; logical xor. |
| [5.38](https://perldoc.perl.org/5.44.0/perl5380delta) | Defined-or and logical-or signature defaults. |
| [5.36](https://perldoc.perl.org/5.36.0/perl5360delta) | Stable regex sets and noncapturing variable-length lookbehind. |
| [5.34](https://perldoc.perl.org/5.36.0/perl5340delta) | Explicit octal literals and whitespace within braced regex constructs. |
| [5.32](https://perldoc.perl.org/5.36.0/perl5320delta) | Chained comparisons and stable Unicode script runs. |
| [5.28](https://perldoc.perl.org/5.36.0/perl5280delta) | Aggregate state initialization and deleting key/value slices. |
| [5.26](https://perldoc.perl.org/5.36.0/perl5260delta) | Indented heredocs and the capture array. |
| [5.24](https://perldoc.perl.org/5.36.0/perl5240delta) | Unicode line-break boundaries. |
| [5.22](https://perldoc.perl.org/5.36.0/perl5220delta) | Unicode word and grapheme boundaries. |
| [5.20](https://perldoc.perl.org/5.36.0/perl5200delta) | Key/value and index/value slices. |
| [5.16](https://perldoc.perl.org/5.36.0/perl5160delta) | Automatic named-character support. |
| [5.14](https://perldoc.perl.org/5.36.0/perl5140delta) | Regex modifier controls, ASCII classes and scoped package declarations. |
| [5.12](https://perldoc.perl.org/5.36.0/perl5120delta) | Package versions, array iteration functions and temporary hash deletion. |
| [5.10](https://perldoc.perl.org/5.36.0/perl5100delta) | Regex enhancements, binary byte-order controls, C3 resolution and UNITCHECK. |

The Unicode 17 example notes additionally use the Unicode Consortium's
[Unicode 17 release information](https://www.unicode.org/versions/Unicode17.0.0/)
for the Sidetic block. Builtin status was checked against the
[5.44 builtin documentation](https://perldoc.perl.org/5.44.0/builtin), not inferred
from the module's overall stability: individual functions can remain experimental.

## December 2026 replenishment

The second pass covered the 5.10–5.36 release notes, including the 5.10.1
maintenance release's new core modules. The 23 additions are appended after
the seven remaining October catalogue topics, preserving their order and all
publication history. Every addition uses the existing 5.36 example runner.

| Topic | Introduced | Reviewed source and constraints |
| --- | --- | --- |
| Automatic error handling with `autodie` | 5.10.1 (core) | [5.10.1 delta](https://perldoc.perl.org/5.36.0/perl5101delta), [autodie](https://perldoc.perl.org/5.36.0/autodie). Explicit supported operations, scalar-backed handles. |
| Inheritance with `parent` | 5.10.1 (core) | [5.10.1 delta](https://perldoc.perl.org/5.36.0/perl5101delta), [parent](https://perldoc.perl.org/5.36.0/parent). Use `-norequire` for packages defined in the example. |
| Branch reset capture groups | 5.10 | The [regex reference](https://perldoc.perl.org/5.36.0/perlre#%28%3F%7Cpattern%29) explicitly dates this feature; the [5.10 delta](https://perldoc.perl.org/5.36.0/perl5100delta) surveys the broader regex changes without naming it separately. |
| Lexically disabling overloading | 5.10.1 | [5.10.1 delta](https://perldoc.perl.org/5.36.0/perl5101delta), [overloading](https://perldoc.perl.org/5.36.0/overloading). Compare results without printing reference addresses. |
| Skipping regions in regex searches | 5.10; stable 5.20 | [5.10 delta](https://perldoc.perl.org/5.36.0/perl5100delta), [accepted features](https://perldoc.perl.org/5.36.0/perlexperiment), [verbs](https://perldoc.perl.org/5.36.0/perlre#Special-Backtracking-Control-Verbs). `(*SKIP)(*FAIL)` can exclude simple quoted spans; not a general parser. |
| Preserved match context | 5.10 | [5.10 delta](https://perldoc.perl.org/5.36.0/perl5100delta), [perlvar](https://perldoc.perl.org/5.36.0/perlvar). Use `/p` explicitly for these variables. The [5.38 documentation correction](https://perldoc.perl.org/5.44.0/perl5380delta) supersedes older claims that it was ignored from 5.20; the old global copying-penalty advice is also obsolete. |
| Role checks with `DOES` | 5.10 | [5.10 delta](https://perldoc.perl.org/5.36.0/perl5100delta), [perlobj](https://perldoc.perl.org/5.36.0/perlobj). A role convention that a class may override, rather than automatic interface checking. |
| Regex conversion for objects | 5.12 | [5.12 delta](https://perldoc.perl.org/5.36.0/perl5120delta), [overload](https://perldoc.perl.org/5.36.0/overload). The new hook is `qr`, not overloading generally. |
| Nondestructive transliteration | 5.14 | [5.14 delta](https://perldoc.perl.org/5.36.0/perl5140delta), [perlop](https://perldoc.perl.org/5.36.0/perlop). `tr///r` returns a copy; distinct from regex substitution. |
| Octal character escapes | 5.14 | [5.14 delta](https://perldoc.perl.org/5.36.0/perl5140delta), [perlop](https://perldoc.perl.org/5.36.0/perlop). `\o{...}` is separate from numeric `0o` literals. |
| Interpreter phase inspection | 5.14 | [5.14 delta](https://perldoc.perl.org/5.36.0/perl5140delta), [perlvar](https://perldoc.perl.org/5.36.0/perlvar). `${^GLOBAL_PHASE}` reports a phase, not the name of a special block. |
| Automatic loading for filehandle methods | 5.14 | [5.14 delta](https://perldoc.perl.org/5.36.0/perl5140delta), [perlfunc](https://perldoc.perl.org/5.36.0/perlfunc). The addition is on-demand `IO::File` loading; methods are older. |
| Persistent substring references | 5.16 | [5.16 delta](https://perldoc.perl.org/5.36.0/perl5160delta), [substr](https://perldoc.perl.org/5.36.0/functions/substr). Negative offsets track the current string end after its length changes. |
| References to core functions | 5.16 | [5.16 delta](https://perldoc.perl.org/5.36.0/perl5160delta), [CORE](https://perldoc.perl.org/5.36.0/CORE). Only supported builtins can be called through references. |
| Computed loop control labels | 5.18 | [5.18 delta](https://perldoc.perl.org/5.36.0/perl5180delta), [perlsyn](https://perldoc.perl.org/5.36.0/perlsyn). Bounded loops and an existing target label. |
| Prototype attributes | 5.20 | [5.20 delta](https://perldoc.perl.org/5.36.0/perl5200delta), [perlsub](https://perldoc.perl.org/5.36.0/perlsub). Call parsing, not signatures or runtime type checking. |
| Unicode sentence boundaries | 5.22 | [5.22 delta](https://perldoc.perl.org/5.36.0/perl5220delta), [perlrebackslash](https://perldoc.perl.org/5.36.0/perlrebackslash). `\b{sb}` can misread abbreviations and preserve trailing spaces. |
| List repetition in assignment targets | 5.22 | [5.22 delta](https://perldoc.perl.org/5.36.0/perl5220delta), [perlop](https://perldoc.perl.org/5.36.0/perlop). Repeat discard slots to extract a later field. |
| Positional format precision | 5.24 | [5.24 delta](https://perldoc.perl.org/5.36.0/perl5240delta), [sprintf](https://perldoc.perl.org/5.36.0/functions/sprintf). Quote dollar signs literally; only positional precision is new here. |
| Readable regex assertion names | 5.28; stable 5.32 | [5.28 delta](https://perldoc.perl.org/5.36.0/perl5280delta), [5.32 delta](https://perldoc.perl.org/5.36.0/perl5320delta), [perlre](https://perldoc.perl.org/5.36.0/perlre). Alphabetic aliases retain the underlying zero-width assertion semantics. |
| Unicode Script Extensions | 5.16 | [5.16 delta](https://perldoc.perl.org/5.36.0/perl5160delta), [Scripts](https://perldoc.perl.org/5.36.0/perlunicode#Scripts). Use explicit `sc` and `scx`; shorthand script properties changed in 5.26. |
| Interpolated Unicode character names | 5.32 | [5.32 delta](https://perldoc.perl.org/5.36.0/perl5320delta), [perlunicode](https://perldoc.perl.org/5.36.0/perlunicode). Plain `\p{Name=...}` supports interpolation; wildcard subpatterns are still experimental. |
| Strict and warnings in a version declaration | 5.36 | [5.36 delta](https://perldoc.perl.org/5.36.0/perl5360delta), [feature](https://perldoc.perl.org/5.36.0/feature). Implicit strict dates to 5.12; implicit warnings is a 5.36 addition. |

The review deliberately leaves out `given`/`when`, smartmatch, lexical `$_`
and container autodereferencing: old release notes describe features that were
later deprecated or removed. Stacked filetests were promoted from the backlog
in the January replenishment below. The bare `\N` regex
escape is also held back: `perlexperiment` says its exact acceptance release
is unclear, whereas the active metadata requires a specific stability milestone.

## January 2027 addition

The double-diamond input operator (`<<>>`) was appended to the queue on
1 January, after the six remaining topics. It was introduced as a stable
feature in [Perl 5.22](https://perldoc.perl.org/5.36.0/perl5220delta#New-double-diamond-operator).
The [I/O operator documentation](https://perldoc.perl.org/5.36.0/perlop#I%2FO-Operators)
confirms that it opens `@ARGV` entries as literal filenames using three-argument
`open`, including arguments that would be pipe commands with `<>`. An explicit
`-` names a file; an initially empty `@ARGV` still defaults to standard input.

The example in `t/catalogue-examples.t` creates two files with fixed contents
inside `File::Temp::tempdir(TMPDIR => 1, CLEANUP => 1)`. One filename ends in
`|`; `<<>>` reads its contents literally. It sets `local @ARGV` explicitly,
checks fixture writes and closes, and prints no temporary paths. The writer
and reviewer prompts now permit these self-created fixtures only for filesystem
topics authorized in the reviewed notes. This resolves the earlier example
constraint using the runner's existing writable `/tmp`.

Validation passed `PERL_TIPS_CONTAINER_TEST=1 prove -Ilib t`: 224 tests across
four files, including the new literal-filename example on Perl 5.36 and the
existing container checks on Perl 5.36 and 5.44. The previous catalogue entries,
their order and publication history were checked to be unchanged. No article
was generated and no model API requests were made.

## January 2027 replenishment

A further 24 stable topics were appended on 1 January after the existing
seven queued subjects. The first addition is stacked filetests; the final one
is `List::Util` numeric products. Together they extend the queue through
1 February without changing the previous order or publication history.

Most additions are missed core-library capabilities. CPAN debut and core
inclusion are different milestones; each entry explains which Perl release first
bundled the relevant API. For example, `List::Util` 1.33 added its quantifier
functions and Perl 5.20 bundled 1.38; `reductions` arrived in 1.54 and Perl 5.32
bundled 1.55; `zip` and `mesh` arrived in 1.56 and Perl 5.36 bundled 1.62.
The existing stable-only policy continues to apply to these module functions.

| Topic | First production Perl availability | References |
| --- | --- | --- |
| stacked filetest operators | 5.10 | [Reference](https://perldoc.perl.org/5.36.0/perlfunc), [perldelta](https://perldoc.perl.org/5.36.0/perl5100delta) |
| reference-keyed field hashes | 5.10 | [Reference](https://perldoc.perl.org/5.36.0/Hash::Util::FieldHash), [perldelta](https://perldoc.perl.org/5.36.0/perl5100delta) |
| date parsing and arithmetic with Time::Piece | 5.10 | [Reference](https://perldoc.perl.org/5.36.0/Time::Piece), [perldelta](https://perldoc.perl.org/5.36.0/perl5100delta) |
| JSON encoding with the core JSON::PP module | 5.14 | [Reference](https://perldoc.perl.org/5.36.0/JSON::PP), [perldelta](https://perldoc.perl.org/5.36.0/perl5140delta) |
| reading CPAN distribution metadata | 5.14 | [Reference](https://perldoc.perl.org/5.36.0/CPAN::Meta), [perldelta](https://perldoc.perl.org/5.36.0/perl5140delta) |
| checking module version requirement ranges | 5.16 | [Reference](https://perldoc.perl.org/5.36.0/CPAN::Meta::Requirements), [perldelta](https://perldoc.perl.org/5.36.0/perl5160delta) |
| Perl version comparisons with version objects | 5.10 | [Reference](https://perldoc.perl.org/5.36.0/version), [perldelta](https://perldoc.perl.org/5.36.0/perl5100delta) |
| cooperative method dispatch with next::method | 5.10 | [Reference](https://perldoc.perl.org/5.36.0/mro), [perldelta](https://perldoc.perl.org/5.36.0/perl5100delta) |
| compiled regex inspection with re utilities | 5.10 | [Reference](https://perldoc.perl.org/5.36.0/re), [perldelta](https://perldoc.perl.org/5.36.0/perl5100delta) |
| list predicates with List::Util any and all | 5.20 | [Reference](https://perldoc.perl.org/5.36.0/List::Util), [perldelta](https://perldoc.perl.org/5.36.0/perl5200delta) |
| filtering and transforming key/value lists | 5.20 | [Reference](https://perldoc.perl.org/5.36.0/List::Util), [perldelta](https://perldoc.perl.org/5.36.0/perl5200delta) |
| deduplicating strings without losing input order | 5.26 | [Reference](https://perldoc.perl.org/5.36.0/List::Util), [perldelta](https://perldoc.perl.org/5.36.0/perl5260delta) |
| running totals with List::Util reductions | 5.32 | [Reference](https://perldoc.perl.org/5.36.0/List::Util), [perldelta](https://perldoc.perl.org/5.36.0/perl5320delta) |
| combining parallel arrays with zip and mesh | 5.36 | [Reference](https://perldoc.perl.org/5.36.0/List::Util), [perldelta](https://perldoc.perl.org/5.36.0/perl5360delta) |
| creating and removing directory trees | 5.10.1 | [Reference](https://perldoc.perl.org/5.36.0/File::Path), [perldelta](https://perldoc.perl.org/5.36.0/perl5101delta) |
| changing file permissions through an open handle | 5.10 | [Reference](https://perldoc.perl.org/5.36.0/perlfunc), [perldelta](https://perldoc.perl.org/5.36.0/perl5100delta) |
| Unicode numeric conversion with Unicode::UCD num | 5.14 | [Reference](https://perldoc.perl.org/5.36.0/Unicode::UCD), [perldelta](https://perldoc.perl.org/5.36.0/perl5140delta) |
| modules without a final true expression | 5.38 | [Reference](https://perldoc.perl.org/5.44.0/feature), [perldelta](https://perldoc.perl.org/5.44.0/perl5380delta) |
| reusing the last successful regex pattern explicitly | 5.38 | [Reference](https://perldoc.perl.org/5.44.0/perlvar), [perldelta](https://perldoc.perl.org/5.44.0/perl5380delta) |
| language-specific sorting with Unicode::Collate::Locale | 5.14 | [Reference](https://perldoc.perl.org/5.36.0/Unicode::Collate::Locale), [perldelta](https://perldoc.perl.org/5.36.0/perl5140delta) |
| inspecting package versions with Module::Metadata | 5.14 | [Reference](https://perldoc.perl.org/5.36.0/Module::Metadata), [perldelta](https://perldoc.perl.org/5.36.0/perl5140delta) |
| classifying operating-system names with Perl::OSType | 5.14 | [Reference](https://perldoc.perl.org/5.36.0/Perl::OSType), [perldelta](https://perldoc.perl.org/5.36.0/perl5140delta) |
| compressing scalar data with the core gzip modules | 5.10 | [Reference](https://perldoc.perl.org/5.36.0/IO::Compress::Gzip), [perldelta](https://perldoc.perl.org/5.36.0/perl5100delta) |
| numeric products with List::Util | 5.20 | [Reference](https://perldoc.perl.org/5.36.0/List::Util), [perldelta](https://perldoc.perl.org/5.36.0/perl5200delta) |

The examples cover ordered deduplication, running totals, parallel arrays,
stable imported `List::Util::any`/`all` (distinct from the experimental native
keywords), field-hash cleanup, fixed date arithmetic, JSON encoding, version
ranges, cooperative method calls, collation and in-memory gzip. Filesystem
examples create and operate only on their own fixtures under a private
`File::Temp` directory. `module_true` is enabled inside the fixture module,
not merely in its caller. `Module::Metadata` is demonstrated on trusted source:
its version extraction can evaluate code, so it is not advertised as a safe
parser for arbitrary untrusted modules.

New examples use Perl 5.36 except `module_true` and
`${^LAST_SUCCESSFUL_PATTERN}`, which use the existing Perl 5.44 runner for
features introduced in 5.38. Reference URL validation now accepts ordinary
mixed-case module identifiers and underscores, retaining the fixed perldoc host,
version prefix and ban on arbitrary path segments. Existing percent-encoding
rules apply to the new links too.

The release-note review also exposed an incorrect statement in the older
match-context notes and 21 December post. They now explicitly use `/p` and no
longer repeat the superseded claim that it has been ignored since Perl 5.20;
Perl 5.38's release notes document that documentation correction. The existing
example already used `/p`, so its executable code and output were preserved.

Validation passed `PERL_TIPS_CONTAINER_TEST=1 prove -Ilib t`: 250 tests across
four files, including all 48 catalogue examples in their selected isolated
runtimes and the existing Perl 5.36/5.44 sandbox checks. All 27 distinct new
documentation/release-note URLs were fetched successfully. The site build and
Markdown checks passed, and publication history and existing queue order were
verified unchanged. No model API requests were made and no new posts were
generated.

## Suggested revisits for later review

These are editorial suggestions recorded on 1 January 2027, not additions to
the active queue. Revisit support has not been implemented. The aim is to reuse
useful stable features with a different problem, application or edge case;
changing names and input values alone would not make a useful follow-up.

| Feature and existing example | Suggested new example or focus |
| --- | --- |
| [`state`: a persistent ticket counter](../_posts/2026-10-12-state.md) | Memoize a pure calculation. Show cache hits and misses, including a legitimate cached zero, rather than another counter. |
| [Signatures: positional invoice arguments](../_posts/2026-10-15-signatures.md) | A small logger with a required category and a slurpy list of values. Show calls with zero, one and several trailing values. |
| [Postfix dereferencing: reading nested queue data](../_posts/2026-10-16-postderef.md) | Update an API response through array/hash references and demonstrate which edits affect the original, as distinct from editing a copy. |
| [`try`/`catch`: reject invalid entries in a batch](../_posts/2026-10-19-try-catch.md) | Catch structured exception objects, handle a known failure type and rethrow an unexpected one. Preserve the object rather than flattening every failure into a string. |
| [Multi-variable loops: alternating stock names and quantities](../_posts/2026-10-20-multi-variable-for.md) | Process a flat list of coordinate triples, including explicit handling of an incomplete final group. |
| [Weak references: observing an object's lifetime](../_posts/2026-10-29-builtin-weak-references.md) | Break a parent/child reference cycle with a weak parent link and demonstrate object cleanup without printing memory addresses. |
| [`refaddr`: deduplicate shared references](../_posts/2026-10-30-builtin-reference-identity.md) | Use a visited set while walking a small cyclic object graph so shared nodes are processed once and traversal terminates. |
| [Chained comparisons: range checks on fixed values](../_posts/2026-11-06-chained-comparisons.md) | Put a counted function call in the middle of a comparison chain. Demonstrate evaluation once and short-circuiting instead of another range-filter example. |
| [Indented heredocs: an interpolated deployment notice](../_posts/2026-11-09-indented-heredocs.md) | Embed a literal SQL or configuration template containing dollar signs and backslashes, using a single-quoted indented heredoc. No database connection is needed. |
| [Key/value hash slices: selecting configuration fields](../_posts/2026-11-11-key-value-hash-slices.md) | Take before/after snapshots of selected fields and generate a concise change log, ignoring unrelated fields. |
| [Recursive patterns: validate a complete balanced expression](../_posts/2026-11-20-recursive-patterns.md) | Extract balanced parenthesized groups from surrounding prose, including nested groups, rather than validate the entire input. Keep inputs bounded. |
| [`delete local`: hide and restore hash entries](../_posts/2026-11-28-delete-local.md) | Remove an option for a nested callback and show restoration after the callback throws. Distinguish absent keys from keys containing `undef`. |
| [`fc`: caseless lookup while preserving spelling](../_posts/2026-12-05-fc.md) | Detect case-folding collisions before building a unique username index. Explain why retaining original spelling does not by itself prevent duplicate canonical keys. |
| [`__SUB__`: anonymous recursion](../_posts/2026-12-08-current-sub.md) | An anonymous visitor that walks nested arrays and collects their leaf values without a globally named recursive helper. |
| [Lexical subs: private receipt-formatting helpers](../_posts/2026-12-09-lexical-subs.md) | A factory returning a parser whose private helper captures its configuration. Demonstrate two independently configured instances. |
| [Nondestructive substitution: normalize identifiers](../_posts/2026-12-12-nondestructive-substitution.md) | Produce public and internal views of a message from one untouched original, using different substitution pipelines. |
| [Named captures: extract log fields](../_posts/2026-12-13-named-captures.md) | Use a named backreference to require a quoted value to close with the same delimiter it opened with. Define the treatment of escapes explicitly. |
| [Regex skip/fail: leave simple quoted spans untouched](../_posts/2026-12-20-regex-skip-fail.md) | Extend the earlier example to recognize escaped quotes inside quoted spans before replacing words outside them. State the supported quoting rules. |

Before turning a suggestion into a queue entry, compare it with every existing
post on that feature and check a standalone example. Retain the original
publication history and feature/version facts. A later implementation should
identify the particular lesson separately from its underlying feature and give
the writer and reviewer the earlier material to avoid accidental repetition.

## Ideas held for later review

These are useful future subjects but are not active stable topics. Current
generation keeps warnings enabled and does not suppress experimental warnings.
Recheck the [current experimental-feature list](https://perldoc.perl.org/5.44.0/perlexperiment)
when a new Perl release arrives.

| Idea | First production release | Reason to hold |
| --- | --- | --- |
| Named parameters in signatures | 5.44 | `experimental::signature_named_parameters`; distinct from stable positional signatures. |
| Aliased references in multi-variable loops | 5.44 | Requires experimental `refaliasing` and `declared_refs`. |
| Enhanced `/xx` character classes | 5.44 | `experimental::enhanced_xx`; distinct from the existing stable `/xx` modifier. |
| Native `any` and `all` keywords | 5.42 | Experimental keyword features; do not confuse these with List::Util functions. |
| The new `class` system, fields and accessors | 5.38 onward | The class system remains experimental, including related reader/writer and lexical-method declarations. Ordinary lexical-sub invocation via `->&` does not require it. |
| `defer` and `finally` | 5.36 | Remain experimental; stable try/catch does not make these stable. |
| Other builtin utilities | Various | `is_bool`, `inf`, `nan`, `created_as_*`, `stringify`, `export_lexically` and `load_module` are not part of the stable builtin bundle. |

## Replenishing the queue

For each new stable Perl release, read its perldelta first, then work backwards
through older deltas for missed practical changes. Confirm each idea in the
versioned reference documentation and check its experimental status. Add
accurate introduction and stability milestones, a supported test version,
reviewed notes, aliases and both documentation links. Keep one canonical ID per
subject and preserve covered IDs; do not reset publication history to replenish
the queue. One-time initialization of aggregate state variables is separate from
the original scalar-state introduction, for example, while renamed aliases of
the same feature belong in one entry.

Add a new interpreter version to the generator and sandbox allowlists, workflow
image preparation and container tests before activating topics that need it.
Run the offline tests and real container checks for both supported runtimes.
Topic exhaustion still fails explicitly instead of allowing invented subjects.

## Validation

The December replenishment passed `PERL_TIPS_CONTAINER_TEST=1 prove -Ilib t`
locally: 198 tests across four files, including 23 new exact-output catalogue
examples on Perl 5.36 and the existing isolation and syntax checks on both
Perl 5.36 and 5.44. New examples live in `t/catalogue-examples.t` and run through
the same restricted container runner as generated articles. Existing catalogue
entries and publication history were also checked to be unchanged; the next
topic remains lexical subroutines. These checks make no model API requests.

The [validation run](https://github.com/davorg/perl-tips/actions/runs/39116410630)
passed the 103-test offline suite and all 41 sandbox tests with both real Docker
images. New smoke examples cover the actual 5.44 interpreter, stable try/catch,
multi-variable loops, builtin imports, signature defaults, Unicode 17, logical
xor assignment, lexical-sub method invocation and UTF-8 source. An initial
encoding test exposed the same-line pragma issue described above; the corrected
test passes with the pragma on its own earlier line. Local workflow lint and
the site build also passed. The internal review document is excluded from the
published site. These checks verify the generator and representative syntax;
every future article still goes through execution and independent prose review.
