---
title: "Parse log fields with readable named captures"
feature: "named-captures"
feature_name: "named regular expression captures"
perl_version: "5.36"
description: "Learn about named regular expression captures in Perl. (?<name>...) names a capture; $+{name} accesses it after a successful match."
date: 2026-12-13
tags: ["named-captures"]
layout: single
---

Parsing structured log records with numbered captures can make maintenance awkward: adding a capturing group may require updating the numbers used throughout the surrounding code. Named captures let a pattern describe each field's purpose directly. This example extracts a date, severity, and job count, then produces a small report while rejecting malformed records.

```perl
use v5.36;

my @records = (
    '2026-04-17 INFO jobs=12',
    '2026-04-18 WARN jobs=0',
    '2026-04-19 INFO jobs=7 trailing',
    'not a record',
);

my $record_pattern = qr/\A
    (?<date>[0-9]{4}-[0-9]{2}-[0-9]{2})
    [ ]
    (?<level>INFO|WARN|ERROR)
    [ ]jobs=
    (?<jobs>[0-9]+)
\z/x;

my $total = 0;

for my $record (@records) {
    if ($record =~ $record_pattern) {
        my ($date, $level, $jobs) = @+{qw(date level jobs)};
        $total += $jobs;
        say "$date [$level]: $jobs jobs";
    }
    else {
        say "Rejected: $record";
    }
}

say "Total jobs: $total";

```

Expected output:

```text
2026-04-17 [INFO]: 12 jobs
2026-04-18 [WARN]: 0 jobs
Rejected: 2026-04-19 INFO jobs=7 trailing
Rejected: not a record
Total jobs: 12

```

Named regular expression captures were introduced in Perl 5.10 and have been stable since that release. The syntax `(?<name>...)` assigns a name to a capturing group. After a successful match, `$+{name}` accesses that group's captured text.

Here, `$record_pattern` names three fields: `date`, `level`, and `jobs`. The anchors `\A` and `\z` require the entire record to match, so the line containing trailing text is rejected rather than partially accepted. The `/x` modifier allows the pattern to span readable, indented lines; `[ ]` explicitly matches each required space.

Inside the successful branch, the hash slice `@+{qw(date level jobs)}` retrieves those same named captures in a specified order. It assigns their values to ordinary lexical variables before processing continues. This keeps later reporting independent of the capture state, which another successful match could change. Accessing captures only in the successful branch also avoids treating a failed record as newly captured data.

The program sums the captured job counts, including zero, and reports rejected records separately. Named captures improve extraction readability, but they do not supply domain validation: the date pattern checks numeric shape, not whether a calendar date exists. Likewise, the count accepts only nonnegative decimal digits. Adjust those rules deliberately when adapting this parser to real logs.

Example tested with Perl 5.36.

## More details

[named regular expression captures in the Perl documentation](https://perldoc.perl.org/5.36.0/perlre#Capture-groups).

[Read the perldelta behind this tip](https://perldoc.perl.org/5.36.0/perl5100delta).
