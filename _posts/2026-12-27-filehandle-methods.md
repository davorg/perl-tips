---
title: "Read filehandle lines without explicitly importing IO modules"
feature: "filehandle-methods"
feature_name: "automatic loading for filehandle methods"
perl_version: "5.36"
description: "Learn about automatic loading for filehandle methods in Perl. Since 5.14 an unresolved method call on a filehandle loads IO::File on demand and retries metho..."
date: 2026-12-27
tags: ["filehandle-methods"]
layout: single
---

When processing line-oriented data, you may want to use `$fh->getline` without adding an explicit module import solely to make the filehandle method available. Perl 5.14 introduced automatic loading for unresolved filehandle method calls. This Perl 5.36 example reads an in-memory inventory, preserves a zero quantity, and prints a deterministic summary without touching the filesystem.

```perl
use v5.36;

my $input = "widget,3\ngadget,0\nsprocket,7\n";
open my $fh, '<', \$input or die "Cannot open scalar: $!";

my $rows = 0;
my $total = 0;

while (defined(my $line = $fh->getline)) {
    chomp $line;
    my ($name, $quantity) = split /,/, $line, 2;
    printf "%s: %d\n", $name, $quantity;
    ++$rows;
    $total += $quantity;
}

close $fh or die "Cannot close scalar: $!";
printf "Rows: %d; total quantity: %d\n", $rows, $total;

```

Expected output:

```text
widget: 3
gadget: 0
sprocket: 7
Rows: 3; total quantity: 10

```

The program opens a reference to `$input` for reading, creating a scalar-backed filehandle in `$fh`. This provides a real filehandle interface without requiring a disk file, making the example self-contained and suitable for small parser tests.

The first `$fh->getline` call demonstrates the selected behavior. Since Perl 5.14, an unresolved method call on a filehandle loads `IO::File` on demand and retries method resolution. This automatic-loading behavior was stable starting in 5.14; filehandle methods themselves were not introduced by that release. Neither `IO::File` nor `IO::Handle` is explicitly imported here.

Each successful `getline` call returns the next line, including its terminating newline when present. The `defined` test distinguishes a returned line from the undefined value returned at end of input. `chomp` removes the newline, and `split` separates each product name from its quantity. The program prints records in input order and accumulates both the row count and the quantity total. The zero quantity is retained as an ordinary record.

`use v5.36;` enables strictness and warnings, and the program uses no experimental syntax. Both `open` and `close` have explicit failure checks. The comma-separated input is deliberately simple: this parser does not support quoted fields or embedded commas. Automatic loading supplies method resolution, not input validation or a general CSV parser.

Example tested with Perl 5.36.

## More details

[automatic loading for filehandle methods in the Perl documentation](https://perldoc.perl.org/5.36.0/perlfunc).

[Read the perldelta behind this tip](https://perldoc.perl.org/5.36.0/perl5140delta).
