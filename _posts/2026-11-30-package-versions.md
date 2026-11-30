---
title: "Declare a package and its version together"
feature: "package-versions"
feature_name: "versions in package declarations"
perl_version: "5.36"
description: "Learn about versions in package declarations in Perl. package Name VERSION sets the package version at compile time from a literal. It does not load a module..."
date: 2026-11-30
tags: ["package-versions"]
layout: single
---

When maintaining a small library, keeping its namespace and release number together makes the package metadata easier to find. A separate assignment to `$VERSION` is not necessary when the version is a literal. Put it directly in the `package` declaration instead. This also makes the version available during compilation, which matters when compile-time code needs to inspect it.

```perl
use v5.36;

package Local::Invoice 2.75;

BEGIN {
    say "Compile-time version: $Local::Invoice::VERSION";
}

sub heading {
    return 'Invoice preview';
}

package main;

say 'Starting runtime work';
say Local::Invoice::heading();
say "Runtime version: $Local::Invoice::VERSION";

```

Expected output:

```text
Compile-time version: 2.75
Starting runtime work
Invoice preview
Runtime version: 2.75

```

The declaration `package Local::Invoice 2.75;` selects the package and sets `$Local::Invoice::VERSION` from the literal version at compile time. The following `BEGIN` block prints that value while Perl is still compiling the program. Its output therefore appears before the ordinary runtime message, even though that runtime message belongs to the main application.

The `heading` subroutine is defined in the selected package. After `package main;` switches back to the application's namespace, the program calls `Local::Invoice::heading()` and prints the same package version again. The two version lines demonstrate that the value was already available during compilation and remains available during execution. Explicitly returning to `main` also makes the boundary between package code and application code easy to see.

Versioned package declarations were introduced in Perl 5.12 and have been stable since Perl 5.12. This standalone example targets Perl 5.36; `use v5.36;` keeps strictness and warnings enabled.

Keep the two version numbers conceptually separate: `2.75` describes this package, whereas `use v5.36;` specifies the interpreter requirement. The package declaration neither loads a module nor establishes a minimum Perl version. Its version must be a literal, so this form is appropriate when the release number is known directly in the source, rather than computed from configuration or runtime data.

Example tested with Perl 5.36.

## More details

[versions in package declarations in the Perl documentation](https://perldoc.perl.org/5.36.0/perlfunc).

[Read the perldelta behind this tip](https://perldoc.perl.org/5.36.0/perl5120delta).
