---
title: "Normalize strings without changing the original values"
feature: "nondestructive-substitution"
feature_name: "nondestructive substitution"
perl_version: "5.36"
description: "Learn about nondestructive substitution in Perl. The /r substitution modifier returns the modified string and preserves the original; it does not return a re..."
date: 2026-12-12
tags: ["nondestructive-substitution"]
layout: single
---

When preparing submitted identifiers for lookup, you may need a normalized key while retaining the exact original for display or auditing. Ordinary `s///` changes its target, so using it directly inside `map` can accidentally alter the input list. The `/r` substitution modifier lets you derive cleaned strings without overwriting the submitted values. Here, whitespace-padded order labels become hyphenated keys, and the originals remain available for comparison.

```perl
use v5.36;

my @submitted = (
    '  order 1042  ',
    'order   1043',
    'order-1044',
);

my @normalized = map {
    my $trimmed = $_ =~ s/^\s+|\s+$//gr;
    $trimmed =~ s/\s+/-/gr;
} @submitted;

for my $i (0 .. $#submitted) {
    say "Original: [$submitted[$i]]";
    say "Key:      [$normalized[$i]]";
}

my $unchanged = $submitted[2] =~ s/\s+/-/gr;
say "No match: [$unchanged]";

```

Expected output:

```text
Original: [  order 1042  ]
Key:      [order-1042]
Original: [order   1043]
Key:      [order-1043]
Original: [order-1044]
Key:      [order-1044]
No match: [order-1044]

```

The `s/PATTERN/REPLACEMENT/r` form performs a nondestructive substitution: it returns the resulting string while leaving its source unchanged. The `/r` modifier was introduced in Perl 5.14 and has been stable since that release. This program targets Perl 5.36; `use v5.36;` keeps strict checking and warnings enabled.

Inside `map`, `$_` refers to each submitted value. The first substitution removes leading or trailing whitespace. Its `/g` modifier allows both ends to be processed, while `/r` makes the expression produce a string for `$trimmed` without changing `$_`. The second substitution replaces every remaining whitespace run with one hyphen. Its returned string becomes the corresponding element of `@normalized`.

The indexed loop prints each original alongside its derived key in input order. Brackets make the preserved leading and trailing spaces visible. The final substitution deliberately finds no whitespace and returns the original text, demonstrating that a failed match still yields a usable string.

Do not interpret this result as a replacement count or a success flag. An unchanged nonempty string can be true, while a successfully transformed empty string can be false. If the caller needs to know whether normalization changed anything, compare the returned string with the original. This example only trims whitespace and collapses internal whitespace into hyphens; it does not validate order identifiers or guarantee unique keys.

Example tested with Perl 5.36.

## More details

[nondestructive substitution in the Perl documentation](https://perldoc.perl.org/5.36.0/perlop#s%2FPATTERN%2FREPLACEMENT%2Fmsixpodualngcer).

[Read the perldelta behind this tip](https://perldoc.perl.org/5.36.0/perl5140delta).
