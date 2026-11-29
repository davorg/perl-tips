---
title: "Traverse array indexes and values without manual counters"
feature: "array-iteration-functions"
feature_name: "keys values and each on arrays"
perl_version: "5.36"
description: "Learn about keys values and each on arrays in Perl. keys, values and each accept arrays. each @array yields an index and value in list context and maintains ..."
date: 2026-11-29
tags: ["array-iteration-functions"]
layout: single
---

When an ordered list needs numbered reporting or a lookup into a parallel array, you need both an element and its position. A manually incremented counter works, but it adds bookkeeping that can drift away from the data.

Perl's `keys`, `values`, and `each` accept arrays as well as hashes. Use them to obtain indexes, collect values, or traverse index-value pairs directly. This small build schedule demonstrates all three operations while calculating a total duration.

```perl
use v5.36;

my @jobs = ('compile', 'test', 'package');

my @indexes = keys @jobs;
my @names = values @jobs;

say 'Indexes: ', join(', ', @indexes);
say 'Jobs: ', join(', ', @names);

my @durations = (8, 13, 5);
my $total = 0;

say 'Schedule:';
while (my ($index, $job) = each @jobs) {
    my $seconds = $durations[$index];
    $total += $seconds;
    say "  $index: $job ($seconds seconds)";
}
say "Total: $total seconds";

```

Expected output:

```text
Indexes: 0, 1, 2
Jobs: compile, test, package
Schedule:
  0: compile (8 seconds)
  1: test (13 seconds)
  2: package (5 seconds)
Total: 26 seconds

```

The program begins with `use v5.36;`, keeping strict checking and warnings enabled. Array support for `keys`, `values`, and `each` was introduced in Perl 5.12 and has been stable since that release.

In list context, `keys @jobs` produces the array's indexes, while `values @jobs` produces its element values. Assigning those results to `@indexes` and `@names` captures lists that can be displayed with `join`. Unlike hash traversal, these array operations follow index order.

The loop uses `each @jobs` in list context to obtain an index and its corresponding value together. The index selects the matching duration from `@durations`; the value supplies the job name. This keeps the relationship explicit without maintaining and incrementing a separate counter. The example assumes both arrays have matching positions and lengths.

The loop condition is a list assignment, so an index of zero or a false-looking element value does not prematurely end traversal. At exhaustion, `each` returns an empty list and the loop stops.

Remember that `each` maintains an iterator: successive calls advance through the array rather than starting over. Calling `keys` or `values` on that array resets its iterator, so avoid inserting those calls into an active traversal. Do not mutate the array while iterating; finish traversal before adding, removing, or replacing elements.

Example tested with Perl 5.36.

## More details

[keys values and each on arrays in the Perl documentation](https://perldoc.perl.org/5.36.0/perlfunc).

[Read the perldelta behind this tip](https://perldoc.perl.org/5.36.0/perl5120delta).
