---
title: "Trace compilation boundaries before each unit executes"
feature: "unitcheck-blocks"
feature_name: "UNITCHECK compilation hooks"
perl_version: "5.36"
description: "Learn about UNITCHECK compilation hooks in Perl. UNITCHECK runs just after its compilation unit finishes compiling, unlike CHECK at the main compilation/exec..."
date: 2026-12-04
tags: ["unitcheck-blocks"]
layout: single
---

When diagnosing initialization order, you may need to distinguish finishing one compilation unit from finishing the main compilation phase. A startup message alone cannot show that difference, especially when a program later compiles code through string `eval`.

`UNITCHECK` blocks provide a hook just after their compilation unit finishes compiling. Introduced and stable in Perl 5.10, they are available in Perl 5.36. This program contrasts `UNITCHECK` with `CHECK`, then compiles a second, embedded unit during execution so you can see exactly when each hook runs.

```perl
use v5.36;

UNITCHECK {
    say 'main: compilation unit finished';
}

CHECK {
    say 'main: compilation-to-execution transition';
}

say 'runtime: before string eval';

my $ok = eval q{
    UNITCHECK {
        say 'eval: compilation unit finished';
    }

    say 'eval: executing compiled code';
    1;
};

die $@ unless $ok;

say 'runtime: after string eval';

```

Expected output:

```text
main: compilation unit finished
main: compilation-to-execution transition
runtime: before string eval
eval: compilation unit finished
eval: executing compiled code
runtime: after string eval

```

The main program and the string passed to `eval` are separate compilation units. The first `UNITCHECK` block runs when compilation of the main unit finishes. The `CHECK` block then marks the main compilation/execution transition. Only afterward does ordinary execution reach the first runtime message.

String `eval` makes the distinction useful and visible. When execution reaches it, Perl compiles its string as another unit. That unit's `UNITCHECK` block runs immediately after compilation finishes, before the string's ordinary statements execute. Consequently, the eval compilation message appears between the outer runtime message and the eval execution message. A compilation unit can therefore finish after the main program has already started running; `UNITCHECK` is not simply another name for a program-start hook.

The final `1` makes successful evaluation return a true value. The outer `die $@ unless $ok;` reports an evaluation failure instead of silently continuing. All input is embedded, and the program loads no external files. `use v5.36;` keeps strictness and warnings enabled.

Keep these hooks focused on work that belongs at compilation-unit completion. Ordinary assignments in the same unit have not necessarily executed when its `UNITCHECK` block runs, so do not treat runtime-initialized data as already available. This example deliberately uses fixed messages to expose timing without introducing that dependency.

Example tested with Perl 5.36.

## More details

[UNITCHECK compilation hooks in the Perl documentation](https://perldoc.perl.org/5.36.0/perlmod).

[Read the perldelta behind this tip](https://perldoc.perl.org/5.36.0/perl5100delta).
