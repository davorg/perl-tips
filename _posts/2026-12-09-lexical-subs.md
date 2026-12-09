---
title: "Keep receipt formatting helpers inside their owning block"
feature: "lexical-subs"
feature_name: "lexical subroutines"
perl_version: "5.36"
description: "Learn about lexical subroutines in Perl. Lexically scoped subroutine names; stable and always available since 5.26."
date: 2026-12-09
tags: ["lexical-subs"]
layout: single
---

A receipt-building routine often needs a small formatting helper that has no useful meaning elsewhere. Defining an ordinary package subroutine gives that implementation detail a broader name than it needs and can create collisions with other helpers. A lexical subroutine lets you keep a named, reusable operation inside the block that owns it. Here, `my sub money` formats integer cent amounts while sharing the block's currency setting, keeping the receipt loop readable without adding a package-level helper.

```perl
use v5.36;

my @items = (
    { name => 'Notebook', quantity => 2, cents => 375 },
    { name => 'Pen',      quantity => 3, cents => 125 },
);

{
    my $currency = 'USD';

    my sub money ($cents) {
        return sprintf '%s %d.%02d',
            $currency, int($cents / 100), $cents % 100;
    }

    my $total = 0;
    for my $item (@items) {
        my $subtotal = $item->{quantity} * $item->{cents};
        $total += $subtotal;
        say "$item->{name} x$item->{quantity}: ", money($subtotal);
    }

    say 'Total: ', money($total);
}

say 'Receipt complete.';

```

Expected output:

```text
Notebook x2: USD 7.50
Pen x3: USD 3.75
Total: USD 11.25
Receipt complete.

```

The declaration `my sub money` creates a lexically scoped subroutine name. Calls to `money` within the enclosing block resolve to that helper, without installing an ordinary package subroutine of that name. After the block ends, that lexical name is no longer available. This is name visibility, not an access-control mechanism.

The helper also closes over the lexical variable `$currency`. Each call combines that captured value with the amount passed through the signature parameter `$cents`. There is no need to pass the currency repeatedly or store it in a package variable. Declare the helper before its callers so that its name is in scope where it is used.

The loop calculates each subtotal from quantity and unit price, then uses the same formatter for both line items and the final total. Integer cents keep these particular calculations free of fractional currency arithmetic. Inside `sprintf`, `int` selects the whole-dollar portion and `%` supplies the remaining cents; `%02d` pads that remainder to two digits. This formatter is deliberately limited to small, nonnegative integer cent amounts, not general financial rounding or locale-aware currency presentation.

Lexical subroutines were introduced in Perl 5.18 and became stable and always available in Perl 5.26. This Perl 5.36 program therefore needs no experimental feature pragma. The opening `use v5.36;` keeps strict checking and warnings enabled.

Example tested with Perl 5.36.

## More details

[lexical subroutines in the Perl documentation](https://perldoc.perl.org/5.36.0/perlsub#Lexical-Subroutines).

[Read the perldelta behind this tip](https://perldoc.perl.org/5.36.0/perl5260delta).
