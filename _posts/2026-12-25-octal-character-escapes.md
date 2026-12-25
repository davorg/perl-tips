---
title: "Keep octal character escapes distinct from adjacent digits"
feature: "octal-character-escapes"
feature_name: "unambiguous octal character escapes"
perl_version: "5.36"
description: "Learn about unambiguous octal character escapes in Perl. \\o{...} denotes a character by its octal code point in double-quoted strings and regexes. Braces mak..."
date: 2026-12-25
tags: ["octal-character-escapes"]
layout: single
---

When a string or regex specifies a character by its octal code point, a neighboring digit can make the intended boundary difficult to read. Regexes add another concern: readers must distinguish character escapes from numbered backreferences. The braced `\o{...}` character escape, introduced and stable in Perl 5.14, makes that boundary explicit. This Perl 5.36 example builds a record marker, filters matching records, and places an octal escape alongside a backreference.

```perl
use v5.36;

my $marker = "\o{101}7";
my @records = ('A7:ready', 'A8:hold', 'B7:skip', 'A7:done');

say "Marker: $marker";
say 'Marker length: ', length($marker);

for my $record (@records) {
    if ($record =~ /\A\o{101}7:(.+)\z/) {
        say "Accepted: $record; status=$1";
    }
}

my $repeated = 'AA7';
if ($repeated =~ /\A(A)\g{1}\o{67}\z/) {
    say "Repeated-letter match: $repeated";
}

```

Expected output:

```text
Marker: A7
Marker length: 2
Accepted: A7:ready; status=ready
Accepted: A7:done; status=done
Repeated-letter match: AA7

```

The double-quoted string `"\o{101}7"` contains exactly two characters: uppercase A, whose octal code point is 101, followed by the literal digit 7. The closing brace ends the escape before that digit. The call to `length($marker)` verifies this boundary rather than merely relying on how the text looks when printed.

The loop applies the same notation inside a regex. Anchors `\A` and `\z` require a whole-record match, while `\o{101}7:` selects the intended prefix. The capture `(.+)` requires a nonempty status, and `$1` supplies that status immediately after a successful match. The records with different prefixes are skipped, preserving the input order without sorting.

The final test separates three regex concepts visibly: `(A)` captures a letter, `\g{1}` refers back to that capture, and `\o{67}` matches the character 7. An octal character escape is not a numbered backreference, even when both appear in the same pattern.

Use octal escapes when the code-point notation serves a concrete purpose, such as matching an existing format specification. Ordinary printable letters are generally clearer as literals. This notation denotes characters, not an output encoding; the example uses only ASCII characters and needs no encoding setup. It is also separate from the numeric `0o` prefix introduced in Perl 5.34: that prefix expresses a number, not a character escape.

Example tested with Perl 5.36.

## More details

[unambiguous octal character escapes in the Perl documentation](https://perldoc.perl.org/5.36.0/perlop).

[Read the perldelta behind this tip](https://perldoc.perl.org/5.36.0/perl5140delta).
