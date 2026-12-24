---
title: "Normalize ASCII identifiers without changing the originals"
feature: "nondestructive-transliteration"
feature_name: "nondestructive transliteration"
perl_version: "5.36"
description: "Learn about nondestructive transliteration in Perl. The /r modifier on tr/// or y/// returns the transliterated copy and leaves the original unchanged. Witho..."
date: 2026-12-24
tags: ["nondestructive-transliteration"]
layout: single
---

When normalizing identifiers, you may need an uppercase working copy without losing the spelling originally submitted. Copying a value and then modifying it works, but nondestructive transliteration expresses that intention directly. Introduced and stable in Perl 5.14, the `/r` modifier on `tr///` or `y///` returns the transliterated string while leaving its source unchanged. This Perl 5.36 program normalizes a small batch of ASCII identifiers, preserves the originals, and contrasts the returned string with the count produced without `/r`.

```perl
use v5.36;

my @submitted = ('part-ab12', 'rack-cd34', 'bin-ef56');

my @normalized = map { tr/a-z/A-Z/r } @submitted;

for my $i (0 .. $#submitted) {
    say "$submitted[$i] => $normalized[$i]";
}

my $original = 'part-ab12';
my $copy = $original =~ tr/a-z/A-Z/r;

say "Original: $original";
say "Copy: $copy";

my $editable = $original;
my $count = $editable =~ tr/a-z/A-Z/;
say "Without /r: $editable; count=$count";

```

Expected output:

```text
part-ab12 => PART-AB12
rack-cd34 => RACK-CD34
bin-ef56 => BIN-EF56
Original: part-ab12
Copy: PART-AB12
Without /r: PART-AB12; count=6

```

The first transformation uses `map` to build `@normalized` from `@submitted`. For each element, `tr/a-z/A-Z/r` operates on the current `$_` and returns a new string. The `/r` modifier prevents changes to the source element, so both arrays remain available for comparison or later processing. The indexed loop prints them in their original order.

The next transformation makes the target explicit with `$original =~ tr/a-z/A-Z/r`. Assignment captures the returned string in `$copy`; `$original` retains its initial value. This is useful when one spelling must be preserved for display while another is prepared for a downstream system.

The final transformation deliberately omits `/r` and operates on a separate variable, `$editable`. Ordinary `tr///` modifies that variable and returns a count rather than the transformed text. Here, `$count` is six because six lowercase ASCII letters are transliterated. Assigning that result as though it were the converted identifier would therefore be a bug.

Transliteration works character by character: this program maps each lowercase ASCII letter to its uppercase counterpart and leaves digits and hyphens alone. It does not search for words or regular-expression patterns. Use pattern substitution such as `s///r` for pattern-based replacements instead. This deliberately fixed ASCII mapping is not a general Unicode case-conversion recipe.

Example tested with Perl 5.36.

## More details

[nondestructive transliteration in the Perl documentation](https://perldoc.perl.org/5.36.0/perlop).

[Read the perldelta behind this tip](https://perldoc.perl.org/5.36.0/perl5140delta).
