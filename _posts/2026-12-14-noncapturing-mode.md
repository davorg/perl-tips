---
title: "Group regex alternatives without collecting unwanted captures"
feature: "noncapturing-mode"
feature_name: "regular expression noncapturing mode"
perl_version: "5.36"
description: "Learn about regular expression noncapturing mode in Perl. The /n modifier makes ordinary parentheses noncapturing; explicitly named groups still capture."
date: 2026-12-14
tags: ["noncapturing-mode"]
layout: single
---

A log parser often needs parentheses to group alternatives, even when those groups are not fields you want to extract. Ordinary capturing parentheses can then clutter a match's returned list and shift positional captures when the pattern changes. Perl's `/n` regular-expression modifier lets you keep structural parentheses while reserving captures for explicitly named fields.

```perl
use v5.36;

my @lines = (
    'INFO api: ready',
    'WARN worker: retry scheduled',
    'DEBUG api: diagnostic detail',
);

for my $line (@lines) {
    my @fields = $line =~ /
        \A
        (INFO|WARN) [ ]+
        (?<service>[a-z]+) : [ ]*
        (?<message>.+)
        \z
    /nx;

    if (@fields) {
        say "service=$+{service}; message=$+{message}; captures="
            . scalar(@fields);
    }
    else {
        say "Rejected: $line";
    }
}

```

Expected output:

```text
service=api; message=ready; captures=2
service=worker; message=retry scheduled; captures=2
Rejected: DEBUG api: diagnostic detail

```

The `/n` modifier makes ordinary parentheses noncapturing throughout this pattern. Consequently, `(INFO|WARN)` still groups the severity alternatives, but it contributes no captured value. The explicitly named groups `(?<service>...)` and `(?<message>...)` still capture. Noncapturing mode was introduced in Perl 5.22 and has been stable since that release.

The match runs in list context because its result is assigned to `@fields`. Each successful match therefore returns just the two named captures, in their opening-parenthesis order. The printed capture count makes this visible: the severity group does not become a third field. Named captures also remain accessible through `$+{service}` and `$+{message}`, which the program uses immediately after the successful match.

The `/x` modifier allows the layout and indentation inside the pattern. Because unescaped formatting spaces are ignored in that mode, `[ ]+` and `[ ]*` explicitly match spaces in the input. The anchors `\A` and `\z` require the entire line to match. The unsupported severity is rejected rather than partially matched.

Use `/n` when parentheses mostly express structure and captures should be deliberate. It does not remove grouping or change alternation into a different operation. Named groups still occupy numbered capture slots, so this is not a way to eliminate all capture numbering. This particular parser deliberately accepts only two severities, lowercase service names, and nonempty messages.

Example tested with Perl 5.36.

## More details

[regular expression noncapturing mode in the Perl documentation](https://perldoc.perl.org/5.36.0/perlre#n).

[Read the perldelta behind this tip](https://perldoc.perl.org/5.36.0/perl5220delta).
