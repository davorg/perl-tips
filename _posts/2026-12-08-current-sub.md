---
title: "Recurse through nested data without naming your callback"
feature: "current-sub"
feature_name: "__SUB__"
perl_version: "5.36"
description: "Learn about __SUB__ in Perl. __SUB__ refers to the current subroutine, allowing anonymous recursion."
date: 2026-12-08
tags: ["current-sub"]
layout: single
---

A callback that walks nested data often needs to call itself. Giving it a package-level name solely for recursion adds an unnecessary name, while referring back through the variable holding an anonymous subroutine couples its implementation to that variable.

Use `__SUB__` to recurse directly from the running subroutine instead. Introduced and stable in Perl 5.16, it is available with `use v5.36;`, which also enables strictness and warnings. This example totals a small in-memory directory tree using a single anonymous callback.

```perl
use v5.36;

my $tree = {
    name => 'project',
    children => [
        { name => 'README', bytes => 120 },
        {
            name => 'lib',
            children => [
                { name => 'Parser.pm', bytes => 300 },
                { name => 'Writer.pm', bytes => 180 },
            ],
        },
        {
            name => 'assets',
            children => [
                { name => 'logo.png', bytes => 400 },
            ],
        },
    ],
};

my $total_bytes = sub {
    my ($node) = @_;
    my $total = $node->{bytes} // 0;

    for my $child (@{ $node->{children} // [] }) {
        $total += __SUB__->($child);
    }

    return $total;
};

for my $node ($tree, @{ $tree->{children} }) {
    printf "%s: %d bytes\n", $node->{name}, $total_bytes->($node);
}

```

Expected output:

```text
project: 1000 bytes
README: 120 bytes
lib: 480 bytes
assets: 400 bytes

```

The anonymous subroutine stored in `$total_bytes` accepts one node. It starts with that node's own byte count, using `//` to supply zero when the count is undefined. It then visits each child and adds the child's recursively calculated total. Missing children become an empty array reference, so file nodes naturally terminate the recursion.

Inside this callback, `__SUB__` refers to the currently executing subroutine. Consequently, `__SUB__->($child)` invokes the same callback without looking it up through `$total_bytes`. The outer variable is used only to start each traversal; the recursive implementation does not depend on its name or subsequent value.

The final loop reports the complete project followed by its immediate children in array order. Each report starts a fresh traversal, so the project total includes both nested directories, while each directory line includes only its own descendants. No filesystem access is involved: all sizes and relationships come from the supplied data.

This implementation expects a finite, acyclic tree whose byte counts are numeric. It does not detect cycles, validate malformed nodes, or cache previously calculated totals. Extremely deep trees may also encounter recursion limits or warnings; this pattern is best suited to modest nesting.

Example tested with Perl 5.36.

## More details

[__SUB__ in the Perl documentation](https://perldoc.perl.org/5.36.0/feature#The-%27current_sub%27-feature).

[Read the perldelta behind this tip](https://perldoc.perl.org/5.36.0/perl5160delta).
