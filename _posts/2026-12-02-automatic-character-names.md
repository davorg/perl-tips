---
title: "Print readable Unicode symbols from ASCII-only Perl source"
feature: "automatic-character-names"
feature_name: "automatic named character loading"
perl_version: "5.36"
description: "Learn about automatic named character loading in Perl. \\N{FULL CHARACTER NAME} automatically loads the standard character-name support without use charnames...."
date: 2026-12-02
tags: ["automatic-character-names"]
layout: single
---

Reports often need currency signs or mathematical symbols, but literal non-ASCII glyphs can be awkward to review or distinguish in source code. Numeric character values avoid that issue while hiding intent. Named character escapes let an invoice spell out exactly which symbols it needs, keeping the source ASCII-only and readable. On Perl 5.36, `\N{FULL CHARACTER NAME}` also works without an explicit character-name import.

```perl
use v5.36;

binmode STDOUT, ':encoding(UTF-8)';

my $pound = "\N{POUND SIGN}";
my $times = "\N{MULTIPLICATION SIGN}";
my $arrow = "\N{RIGHTWARDS ARROW}";

my @items = (
    ['Notebooks', 3, 250],
    ['Pens',      2, 125],
);

my $total_pence = 0;
for my $item (@items) {
    my ($name, $quantity, $unit_pence) = @$item;
    my $line_pence = $quantity * $unit_pence;
    $total_pence += $line_pence;

    printf "%s: %d %s %s%.2f %s %s%.2f\n",
        $name, $quantity, $times,
        $pound, $unit_pence / 100,
        $arrow, $pound, $line_pence / 100;
}

printf "Total: %s%.2f\n", $pound, $total_pence / 100;

```

Expected output:

```text
Notebooks: 3 × £2.50 → £7.50
Pens: 2 × £1.25 → £2.50
Total: £10.00

```

Each `\N{FULL CHARACTER NAME}` escape identifies a character by its standard name inside a double-quoted string. Perl automatically loads the standard character-name support when these escapes are used; this behavior was introduced and stable in Perl 5.16. No explicit `use charnames` declaration is needed for the full names shown here.

The program assigns three named characters to reusable variables, then prints a small invoice. Each input row supplies a description, quantity, and unit price in pence. Multiplication produces the line amount, and addition accumulates the total. Prices remain integer pence during those calculations; division by 100 happens only when `printf` formats the displayed amounts with two decimal places. The multiplication sign and arrow make the relationship between quantity, price, and amount visible without embedding those glyphs directly in the source.

Character naming, source decoding, and output encoding are separate concerns. Automatic name loading does not enable UTF-8 source or configure output. This program contains only ASCII source text, so it needs no `use utf8;`. The `binmode` call explicitly configures `STDOUT` to encode the resulting character strings as UTF-8. The receiving terminal or application must interpret those bytes as UTF-8 to display them correctly.

Use the exact full character names in the escapes. Naming a character selects that character; it does not provide font support or guarantee how a display will render it.

Example tested with Perl 5.36.

## More details

[automatic named character loading in the Perl documentation](https://perldoc.perl.org/5.36.0/charnames).

[Read the perldelta behind this tip](https://perldoc.perl.org/5.36.0/perl5160delta).
