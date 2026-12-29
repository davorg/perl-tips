---
title: "Measure strings by passing a builtin as a callback"
feature: "core-function-references"
feature_name: "references to core functions"
perl_version: "5.36"
description: "Learn about references to core functions in Perl. Since 5.16 many builtins have real subroutines in the CORE namespace. A reference such as \\&CORE::length ca..."
date: 2026-12-29
tags: ["core-function-references"]
layout: single
---

A callback-based routine may need an operation that Perl already provides as a builtin. If the operation is `length`, writing an anonymous wrapper adds unnecessary code. Store a reference to the builtin itself instead. This example passes that reference into a small measurement routine, keeping iteration separate from the operation applied to each string.

```perl
use v5.36;

sub measure_values {
    my ($measure, @values) = @_;
    return map { $measure->($_) } @values;
}

my @labels = ('', 'Perl', 'callbacks');
my $measure = \&CORE::length;
my @lengths = measure_values($measure, @labels);

for my $index (0 .. $#labels) {
    printf "'%s': %d\n", $labels[$index], $lengths[$index];
}

```

Expected output:

```text
'': 0
'Perl': 4
'callbacks': 9

```

Since Perl 5.16, many builtins have real subroutines in the `CORE` namespace, and references to these callable builtins are stable from that release. The expression `\&CORE::length` obtains a code reference to the builtin `length`. Assigning that reference to `$measure` lets the program pass it around like another callback. The `CORE::` qualification itself predates Perl 5.16; obtaining these builtin subroutine references is the capability highlighted here.

The `measure_values` subroutine receives the callback followed by the values to measure. Its `map` expression invokes `$measure->($_)` once per value and returns the resulting list. Inside `map`, `$_` is the current input value. The caller stores the results in `@lengths`, preserving the order of `@labels`.

The final loop prints each input beside its measured length. Including an empty string makes the zero-length case visible rather than silently skipping it. The other inputs show that the callback computes results from the supplied data instead of returning a fixed value. All inputs are defined ASCII strings, so this example needs neither special output encoding nor handling for undefined values.

This technique does not turn every Perl keyword into a callable subroutine. Use a documented callable builtin such as `length`, rather than assuming any keyword accepts the same treatment. The program targets Perl 5.36 with `use v5.36;`, which keeps strictness and warnings enabled, and uses no experimental features.

Example tested with Perl 5.36.

## More details

[references to core functions in the Perl documentation](https://perldoc.perl.org/5.36.0/perlsub).

[Read the perldelta behind this tip](https://perldoc.perl.org/5.36.0/perl5160delta).
