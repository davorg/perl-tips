---
title: "Control array argument context with explicit prototype attributes"
feature: "prototype-attribute"
feature_name: "explicit subroutine prototype attributes"
perl_version: "5.36"
description: "Learn about explicit subroutine prototype attributes in Perl. The :prototype(...) attribute specifies a calling prototype independently of a subroutine signa..."
date: 2026-12-31
tags: ["prototype-attribute"]
layout: single
---

An array passed to an ordinary subroutine normally expands into its elements. Sometimes a small helper should instead receive one scalar value, letting an array expression supply its count. The `:prototype($)` attribute makes that calling convention explicit without adding a subroutine signature. Knowing which calls honor it prevents surprising differences between named calls and calls through references.

```perl
use v5.36;

sub measure :prototype($) {
    my ($value) = @_;
    return $value;
}

my @jobs = ('compile', 'test', 'package');

my $count = measure @jobs;
say "Queued jobs: $count";

my $state = measure 'ready';
say "Queue state: $state";

my $measure_ref = \&measure;
my $first = $measure_ref->(@jobs);
say "Reference call: $first";

```

Expected output:

```text
Queued jobs: 3
Queue state: ready
Reference call: compile

```

The `:prototype($)` attribute, introduced and stable in Perl 5.20, gives `measure` a calling prototype separately from any signature. This example deliberately declares no signature: `my ($value) = @_;` retrieves the argument through the traditional argument list. Starting with `use v5.36;` keeps strictness and warnings enabled.

The declaration appears before the ordinary call, so the compiler knows the prototype when parsing `measure @jobs`. Its single `$` slot supplies scalar context to `@jobs`. An array evaluated in scalar context produces its element count, so the subroutine receives three rather than the three job names. The returned value becomes `$count`, and the first output line reports that count. The prototype does not itself count anything; it determines the context in which the caller evaluates the expression.

The second call passes a string through exactly the same scalar slot. This demonstrates an important boundary: `$` describes a scalar argument context, not a numeric type requirement. The attribute does not validate values or create parameter variables.

Finally, `$measure_ref->(@jobs)` calls the same subroutine through a code reference. This form does not apply its prototype, so the array supplies its elements as an ordinary argument list. The body takes the first element and ignores the remainder, producing the final output line without an argument-count error.

Use this attribute when a named routine genuinely needs prototype-driven call parsing. Do not rely on it to enforce an interface at runtime, and remember that the declaration must be available when an ordinary call is compiled.

Example tested with Perl 5.36.

## More details

[explicit subroutine prototype attributes in the Perl documentation](https://perldoc.perl.org/5.36.0/perlsub).

[Read the perldelta behind this tip](https://perldoc.perl.org/5.36.0/perl5200delta).
