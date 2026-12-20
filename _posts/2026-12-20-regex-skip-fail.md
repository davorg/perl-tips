---
title: "Replace words while leaving quoted text untouched"
feature: "regex-skip-fail"
feature_name: "skipping regions during regex matching"
perl_version: "5.36"
description: "Learn about skipping regions during regex matching in Perl. A leading alternative REGION(*SKIP)(*FAIL) can exclude already-recognized regions from an unancho..."
date: 2026-12-20
tags: ["regex-skip-fail"]
layout: single
---

A global replacement can accidentally rewrite examples, labels, or other quoted text that should remain untouched. When your input uses simple quoted spans, a leading exclusion alternative lets one substitution replace words elsewhere without first splitting and rebuilding the string. Here, standalone occurrences of cat become dog, while quoted occurrences and the longer word catapult remain unchanged.

```perl
use v5.36;

my $text = q{cat "cat catalog" catapult 'cat' cat.};
say "Before: $text";

my $count = $text =~ s{
    (?: "[^"]*" | '[^']*' ) (*SKIP)(*FAIL)
    |
    \bcat\b
}{dog}gx;

say "After:  $text";
say "Replacements: $count";

```

Expected output:

```text
Before: cat "cat catalog" catapult 'cat' cat.
After:  dog "cat catalog" catapult 'cat' dog.
Replacements: 2

```

The substitution has two alternatives, separated by `|`. The first recognizes a complete, simple double-quoted or single-quoted span. Its character classes consume everything up to the next matching quote. Grouping those patterns with `(?:...)` ensures that both quote styles reach the same backtracking controls.

After a quoted span matches, `(*SKIP)` sets the position where the next search attempt will begin if this attempt fails. Then `(*FAIL)` forces that failure. Together, they prevent the replacement alternative from being tried inside the recognized span. The leading alternative therefore acts as an exclusion rule, rather than as text to replace.

The second alternative, `\bcat\b`, matches the target word outside those excluded spans. Word boundaries keep the occurrence at the start of catapult unchanged. The `g` modifier repeats the substitution throughout the string; `x` permits whitespace and line breaks in the pattern for readability. The value returned by `s///` records the number of replacements, which the program prints alongside the before-and-after text.

Backtracking control verbs were introduced experimentally in Perl 5.10 and accepted as stable in Perl 5.20. This program targets Perl 5.36 and uses no experimental features. Its opening `use v5.36;` also enables strictness and warnings.

This is deliberately not a complete parser for escaped quotes or nested syntax. An escaped quote would be mistaken for a closing delimiter, and an unmatched opening quote would not protect the remaining text. Use this pattern only when the input follows the simple quoting rules shown.

Example tested with Perl 5.36.

## More details

[skipping regions during regex matching in the Perl documentation](https://perldoc.perl.org/5.36.0/perlre#Special-Backtracking-Control-Verbs).

[Read the perldelta behind this tip](https://perldoc.perl.org/5.36.0/perl5100delta).
