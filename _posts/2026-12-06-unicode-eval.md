---
title: "Evaluate generated Perl consistently across string representations"
feature: "unicode-eval"
feature_name: "unicode_eval"
perl_version: "5.36"
description: "Learn about unicode_eval in Perl. String eval interprets characters consistently; does not enable UTF-8 source or make eval safe."
date: 2026-12-06
tags: ["unicode-eval"]
layout: single
---

Code that generates Perl expressions in memory should not change meaning merely because a string's internal storage changes. This matters when assembling expressions containing non-ASCII characters: character content and byte representation are different concerns. The `unicode_eval` feature gives string `eval` consistent character semantics. This self-contained example compares two representations of the same trusted expression and checks that they produce identical character counts.

```perl
use v5.36;
use utf8 ();

my $source = 'length("' . chr(0xE9) . '")';
my $upgraded_source = $source;
utf8::upgrade($upgraded_source);

for my $case (
    ['Original storage', $source],
    ['Upgraded storage', $upgraded_source],
) {
    my ($label, $expression) = @$case;
    my $length = eval $expression;
    die "Evaluation failed: $@" if $@;
    say "$label: $length character";
}

```

Expected output:

```text
Original storage: 1 character
Upgraded storage: 1 character

```

The `unicode_eval` feature was introduced in Perl 5.16 and was stable starting with that release. Here, `use v5.36;` enables it through the version feature bundle while also enabling strictness and warnings. It applies to string `eval`: the source string is interpreted as characters rather than having its interpretation depend on its internal storage representation.

The program constructs a small expression using `chr(0xE9)`, placing one non-ASCII character inside a quoted string literal. Its source file remains entirely ASCII. The expression asks `length` to count the characters in that literal; it does not simply print a predetermined result.

Next, `utf8::upgrade` changes the copy's internal representation without changing its character content. The empty import list in `use utf8 ();` loads the supporting package without enabling UTF-8 source interpretation. Both expressions therefore contain the same characters, and both evaluations return one. Each evaluation checks `$@` immediately so a compilation or execution failure cannot silently masquerade as a useful result.

This feature does not decode incoming UTF-8 bytes, enable UTF-8 source syntax, or make `eval` safe. Decode external data at the appropriate boundary before treating it as characters. More importantly, never evaluate untrusted text: it remains executable Perl with the program's privileges. Prefer ordinary data handling whenever the task does not genuinely require evaluating Perl source.

Example tested with Perl 5.36.

## More details

[unicode_eval in the Perl documentation](https://perldoc.perl.org/5.36.0/feature#The-%27unicode_eval%27-and-%27evalbytes%27-features).

[Read the perldelta behind this tip](https://perldoc.perl.org/5.36.0/perl5160delta).
