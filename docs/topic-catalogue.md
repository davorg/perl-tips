# Topic catalogue review

Reviewed on 2026-10-18, then replenished on 2026-12-08 and 2027-01-01 against
the official Perl release notes and versioned documentation. `data/topics.json`
is the active queue, not publication history. The catalogue has 89 topics;
as of 1 January, 82 are covered and seven remain. Keep the existing IDs when
changing the ordering or improving the notes.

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
whole facility.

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
| Preserved match context | 5.10 | [5.10 delta](https://perldoc.perl.org/5.36.0/perl5100delta), [perlvar](https://perldoc.perl.org/5.36.0/perlvar). `/p` is ignored from 5.20; do not repeat obsolete global copying-penalty claims. |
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
later deprecated or removed. Stacked filetests remain a possible future subject,
pending review and a suitable self-contained filesystem example. The bare `\N` regex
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
