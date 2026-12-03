---
title: "Resolve diamond inheritance methods before shared ancestor implementations"
feature: "c3-method-resolution"
feature_name: "C3 method resolution order"
perl_version: "5.36"
description: "Learn about C3 method resolution order in Perl. use mro 'c3' selects C3 linearization for a package. Use a deterministic diamond hierarchy and inspect mro::g..."
date: 2026-12-03
tags: ["c3-method-resolution"]
layout: single
---

Multiple inheritance can hide a surprising method choice: Perl's default depth-first search may find a shared ancestor's implementation before checking another direct parent. When maintaining a diamond-shaped hierarchy, inspect the actual lookup order before assuming an override will run. C3 method resolution, introduced and stable in Perl 5.10, offers an alternative ordering. This Perl 5.36 program compares the default with a package using `use mro 'c3';`.

```perl
use v5.36;
use mro ();

{
    package Root;
    sub label { return 'Root implementation' }
}

{
    package Left;
    use parent -norequire, 'Root';
}

{
    package Right;
    use parent -norequire, 'Root';
    sub label { return 'Right implementation' }
}

{
    package DepthFirst;
    use parent -norequire, qw(Left Right);
}

{
    package C3Order;
    use parent -norequire, qw(Left Right);
    use mro 'c3';
}

for my $class (qw(DepthFirst C3Order)) {
    my $order = mro::get_linear_isa($class);
    my $object = bless {}, $class;
    say $class, ': ', join(' -> ', @$order);
    say '  label: ', $object->label;
}

```

Expected output:

```text
DepthFirst: DepthFirst -> Left -> Root -> Right
  label: Root implementation
C3Order: C3Order -> Left -> Right -> Root
  label: Right implementation

```

The program builds a diamond: both `Left` and `Right` inherit from `Root`, and each leaf class inherits from `Left` followed by `Right`. Only `Root` and `Right` implement `label`. The declarations use `use parent -norequire` because all packages are defined in this standalone program rather than separate module files.

`DepthFirst` keeps Perl's default depth-first search. Lookup visits `Left`, then its ancestor `Root`, before reaching `Right`. Consequently, `Root::label` wins even though `Right` supplies a more specialized implementation.

Inside `C3Order`, `use mro 'c3';` selects C3 linearization for that package. Here, C3 places both direct parents before their shared ancestor while preserving the declared left-to-right parent ordering. The resulting lookup reaches `Right::label` before `Root::label`.

`mro::get_linear_isa($class)` returns an array reference containing the class's linearized inheritance order. Printing it alongside an actual method call makes the change observable rather than merely asserting which implementation should win. The loop uses a fixed class list, so its output is deterministic.

The pragma is package-specific, not a global replacement for Perl's default resolution strategy. C3 also requires a consistent inheritance ordering; contradictory ordering constraints can produce an error rather than a usable linearization. Inspect the order when changing an existing hierarchy, since selecting C3 can change which inherited implementation runs.

Example tested with Perl 5.36.

## More details

[C3 method resolution order in the Perl documentation](https://perldoc.perl.org/5.36.0/mro).

[Read the perldelta behind this tip](https://perldoc.perl.org/5.36.0/perl5100delta).
