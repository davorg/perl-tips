---
title: "Skip leading record fields without throwaway variables"
feature: "list-repetition-assignment"
feature_name: "list repetition on the left of assignment"
perl_version: "5.36"
description: "Learn about list repetition on the left of assignment in Perl. A repeated list can be part of an assignment target when its elements are valid lvalues. ((und..."
date: 2027-01-02
tags: ["list-repetition-assignment"]
layout: single
---

When records contain leading fields you do not need, positional extraction can become cluttered with throwaway variables. Perl lets a repeated list appear on the left of an assignment, so you can skip a fixed number of fields without naming them individually. Here, every record has two metadata fields before its status. Repeating `undef` discards those fields while keeping the desired destination explicit.

```perl
use v5.36;

my @rows = (
    [101, 'import', 'queued',  'Waiting for a worker'],
    [102, 'sync',   'running', 'Processing records'],
    [103, 'export', 'done',    'Report ready'],
);

for my $row (@rows) {
    my $status;
    ((undef) x 2, $status) = @$row;
    say "Status: $status";
}

```

Expected output:

```text
Status: queued
Status: running
Status: done

```

List repetition in an assignment target was introduced in Perl 5.22 and was stable in that release. The program targets Perl 5.36 with `use v5.36;`, which also enables strictness and warnings.

Each entry in `@rows` is an array reference containing an identifier, a source, a status, and a descriptive message. The loop assigns each reference to `$row`, and `@$row` supplies its fields as the right-hand list of an assignment. Declaring `$status` inside the loop keeps the extracted value local to that iteration.

On the left, `(undef) x 2` repeats a one-element list twice. In this assignment context, those two `undef` positions discard the identifier and source. The following `$status` receives the third field. The fourth field has no corresponding destination and is ignored. Finally, `say` prints the captured status with a newline, preserving the fixed input order.

The outer parentheses are important: they make the repeated list and `$status` one assignment target. This is list repetition with `x`, not scalar string repetition. The feature permits repeated lists in assignment targets when their elements are valid lvalues; it does not make a repeated scalar string assignable or manufacture new named variables.

Keep the input shape in mind. This extraction does not validate record length or field meaning. If a row lacks the third field, `$status` becomes undefined, so production code should validate incomplete records before using the extracted value.

Example tested with Perl 5.36.

## More details

[list repetition on the left of assignment in the Perl documentation](https://perldoc.perl.org/5.36.0/perlop).

[Read the perldelta behind this tip](https://perldoc.perl.org/5.36.0/perl5220delta).
