---
title: "Keep helper package declarations from affecting later code"
feature: "package-blocks"
feature_name: "scoped package declarations"
perl_version: "5.36"
description: "Learn about scoped package declarations in Perl. package Name { ... } limits the package declaration to a block. Symbols remain package symbols rather than b..."
date: 2026-12-01
tags: ["package-blocks"]
layout: single
---

When a Perl file contains several small helper packages, a package declaration can accidentally affect code farther down the file. That can put a subroutine in the wrong namespace or make an unqualified call resolve somewhere unexpected.

Block-form package declarations make the intended boundary explicit. Introduced and stable in Perl 5.14, `package Name { ... }` limits the package selection to the enclosed block. This example gives two document formatters the same subroutine name, then continues defining code in the original package.

```perl
use v5.36;

package Invoice::Text {
    our $prefix = 'Invoice';

    sub render ($id) {
        return "$prefix #$id";
    }
}

package Shipment::Text {
    our $prefix = 'Shipment';

    sub render ($id) {
        return "$prefix #$id";
    }
}

sub render ($id) {
    return "Main #$id";
}

say Invoice::Text::render(42);
say Shipment::Text::render(42);
say render(42);

$Invoice::Text::prefix = 'Reissued invoice';
say Invoice::Text::render(42);

```

Expected output:

```text
Invoice #42
Shipment #42
Main #42
Reissued invoice #42

```

Each `package Name { ... }` declaration selects a namespace for its block. The first block defines `Invoice::Text::render` and the second defines `Shipment::Text::render`. Both subroutines use the short name `render` in their declarations without overwriting one another, because their fully qualified names differ.

After each closing brace, the preceding package is restored automatically. This standalone program starts in `main`, so the final unqualified `sub render` defines `main::render`. The unqualified call `render(42)` therefore prints the main-program message. There is no need for an explicit `package main;` declaration after either helper block.

The braces scope the package selection, not access to its symbols. Each `our $prefix` refers to a package variable; it does not create private storage. The assignment to `$Invoice::Text::prefix` outside the block changes the value used by the next call to `Invoice::Text::render`. Likewise, both package subroutines remain callable by their fully qualified names after their blocks have ended.

Use this form to make namespace boundaries visible when a file contains small helper packages alongside its main code. Do not treat those boundaries as encapsulation or access control. The program uses `use v5.36;`, which keeps strictness and warnings enabled, and its output order is explicit.

Example tested with Perl 5.36.

## More details

[scoped package declarations in the Perl documentation](https://perldoc.perl.org/5.36.0/perlfunc).

[Read the perldelta behind this tip](https://perldoc.perl.org/5.36.0/perl5140delta).
