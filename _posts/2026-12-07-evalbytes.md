---
title: "Evaluate trusted byte-oriented Perl source with explicit encoding"
feature: "evalbytes"
feature_name: "evalbytes"
perl_version: "5.36"
description: "Learn about evalbytes in Perl. Evaluates a byte string as Perl; never evaluate untrusted input."
date: 2026-12-07
tags: ["evalbytes"]
layout: single
---

Sometimes an application already holds trusted Perl source as bytes and needs to execute it without treating the source string as decoded characters. `evalbytes` makes that byte-oriented boundary explicit. This example evaluates a self-contained source fragment that includes UTF-8 literal text and computes a receipt using surrounding lexical values.

```perl
use v5.36;

binmode STDOUT, ':encoding(UTF-8)';

my $quantity = 3;
my $unit_price = 2.50;

# Assemble trusted Perl source containing UTF-8 bytes.
my $source = q{use utf8; sprintf "%s: %.2f", "caf}
    . pack('C*', 0xC3, 0xA9)
    . q{", $quantity * $unit_price;};

my $receipt = evalbytes $source;
my $error = $@;
die "Trusted calculation failed: $error" if length $error;

say $receipt;

```

Expected output:

```text
café: 7.50

```

`evalbytes` was introduced in Perl 5.16 and has been stable since that release. The `use v5.36;` declaration enables it while also enabling strictness and warnings. No experimental syntax is needed.

The program constructs a trusted byte string containing a small receipt calculation. Most of the source is ASCII; `pack('C*', 0xC3, 0xA9)` supplies the two UTF-8 bytes for the accented letter. The outer program therefore needs no non-ASCII source text. The `q{...}` strings preserve the embedded variable names instead of interpolating their values while assembling the source.

Crucially, the evaluated source begins with its own `use utf8;`. Because `evalbytes` treats its argument as bytes, that declaration tells the parser how to interpret the UTF-8 bytes inside the embedded string literal. The evaluated calculation can access the surrounding lexical variables `$quantity` and `$unit_price`. Its final expression, a call to `sprintf`, becomes the return value assigned to `$receipt`.

Immediately after evaluation, the program copies `$@` into `$error` and checks it for an exception. Checking the returned value alone would be incorrect: successful Perl code can return zero, an empty string, or an undefined value. Finally, `binmode` configures standard output to encode the resulting character string as UTF-8.

This is execution, not data parsing or sandboxing. Only evaluate source whose contents and origin you fully control. For ordinary calculations known when you write the program, direct Perl code or a subroutine is simpler; reserve byte-source evaluation for cases that actually require it.

Example tested with Perl 5.36.

## More details

[evalbytes in the Perl documentation](https://perldoc.perl.org/5.36.0/feature#The-%27unicode_eval%27-and-%27evalbytes%27-features).

[Read the perldelta behind this tip](https://perldoc.perl.org/5.36.0/perl5160delta).
