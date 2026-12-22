---
title: "Space out regex character classes without accepting spaces"
feature: "extended-regex"
feature_name: "extended regular expressions with /xx"
perl_version: "5.36"
description: "Learn about extended regular expressions with /xx in Perl. /xx extends /x by ignoring unescaped spaces and tabs inside bracketed character classes. Escape li..."
date: 2026-12-15
tags: ["extended-regex"]
layout: single
---

Validation patterns often become difficult to review when character classes, repetition counts, and separators are packed together. The `/x` modifier allows readable pattern layout, but spaces inside bracketed character classes still count as characters. That can accidentally broaden a validator when someone adds spacing for readability. Introduced and stable in Perl 5.26, `/xx` extends `/x` by ignoring unescaped spaces and tabs inside those classes too. In Perl 5.36, use it to lay out a ticket-code validator while keeping required spaces explicit.

```perl
use v5.36;

my $ticket = qr{
    \A
    [ A-Z ]          # One leading uppercase ASCII letter
    [ A-Z 0-9 ]{2}   # Two more uppercase letters or digits
    \x20             # One required ASCII space
    [ 0-9 ]{4}       # Four decimal digits
    \z
}xx;

my @candidates = (
    'AB7 2048',
    'Z9Q 0000',
    'A 7 2048',
    'AB72048',
    'AB7 20X8',
);

for my $candidate (@candidates) {
    my $result = $candidate =~ $ticket ? 'valid' : 'invalid';
    say "'$candidate' => $result";
}

```

Expected output:

```text
'AB7 2048' => valid
'Z9Q 0000' => valid
'A 7 2048' => invalid
'AB72048' => invalid
'AB7 20X8' => invalid

```

The program compiles a ticket validator with `qr{...}xx`, then applies it to each candidate using `=~`. The required format is three ASCII letters or digits, starting with a letter, followed by one ASCII space and four digits. The `\A` and `\z` anchors require the entire string to match, rather than accepting a valid-looking substring.

The important detail is inside the bracketed character classes. Under `/xx`, `[ A-Z 0-9 ]` has the same matching meaning as `[A-Z0-9]`: its unescaped spaces are layout, not accepted characters. Unescaped tabs inside these classes are also ignored. Consequently, the third candidate fails because its second character is a space, even though the class is written with spaces around its ranges.

Outside character classes, the extended layout also permits indentation and explanatory comments. The separator uses `\x20` to specify an actual ASCII space explicitly. An escaped literal space, written `\ `, is another way to preserve a required space; leaving it unescaped would make it formatting instead.

The first two candidates demonstrate successful matches, including leading zeroes in the numeric portion. The remaining candidates isolate an unwanted space inside the prefix, a missing separator, and a nondigit in the suffix. Explicit ranges keep this particular validator limited to ASCII letters and digits; it does not accept lowercase letters or alternative whitespace separators.

Example tested with Perl 5.36.

## More details

[extended regular expressions with /xx in the Perl documentation](https://perldoc.perl.org/5.36.0/perlre#%2Fx-and-%2Fxx).

[Read the perldelta behind this tip](https://perldoc.perl.org/5.36.0/perl5260delta).
