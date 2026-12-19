---
title: "Compare object identity without invoking overloaded equality"
feature: "overloading"
feature_name: "lexically disabling operator overloading"
perl_version: "5.36"
description: "Learn about lexically disabling operator overloading in Perl. no overloading disables selected overloaded operations within a lexical scope, then normal over..."
date: 2026-12-19
tags: ["overloading"]
layout: single
---

Overloaded comparisons can hide an important distinction: two objects may represent equal values without being the same object. When debugging duplicate invoice totals, you may need both answers without modifying the class or its stored values. The `overloading` pragma lets you temporarily bypass a selected overload within a lexical scope. Here, ordinary application code compares totals, while a small diagnostic block checks whether references identify the same object.

```perl
use v5.36;

{
    package InvoiceTotal;

    use overload
        '==' => sub {
            my ($left, $right) = @_;
            return $left->{cents} == $right->{cents};
        },
        fallback => 1;

    sub new {
        my ($class, $cents) = @_;
        return bless { cents => $cents }, $class;
    }
}

my $first = InvoiceTotal->new(1250);
my $second = InvoiceTotal->new(1250);
my $alias = $first;

say 'Equal totals: ', ($first == $second ? 'yes' : 'no');

{
    no overloading '==';

    say 'Same reference, separate objects: ',
        ($first == $second ? 'yes' : 'no');
    say 'Same reference, alias: ',
        ($first == $alias ? 'yes' : 'no');
}

say 'Equal totals after block: ',
    ($first == $second ? 'yes' : 'no');

```

Expected output:

```text
Equal totals: yes
Same reference, separate objects: no
Same reference, alias: yes
Equal totals after block: yes

```

The program defines an invoice-total class whose overloaded `==` compares stored cents. Both constructed objects contain 1250 cents, so the first comparison succeeds even though they are separate objects. The alias assignment copies the reference rather than constructing another object.

Inside the nested block, `no overloading '==';` disables the selected overloaded operation lexically. With that overload bypassed, ordinary numeric reference comparison distinguishes the two live objects and recognizes the alias. The program prints only the resulting decisions, never raw reference addresses.

After the closing brace, the overloaded comparison applies again. The final successful comparison demonstrates that the suppression did not change either object's data or remove the class's overload definition. It changed how the comparison expressions in that lexical scope were handled.

Keep the disabling block small and name the operation you intend to bypass. This makes the exceptional comparison policy visible without changing comparisons elsewhere. The `overloading` pragma was introduced and became stable in Perl 5.10.1; this program targets Perl 5.36, with strictness and warnings enabled by `use v5.36;`.

The sample overload deliberately supports comparisons between two invoice-total objects only. It is not a general implementation for comparisons against plain numbers or unrelated objects.

Example tested with Perl 5.36.

## More details

[lexically disabling operator overloading in the Perl documentation](https://perldoc.perl.org/5.36.0/overloading).

[Read the perldelta behind this tip](https://perldoc.perl.org/5.36.0/perl5101delta).
