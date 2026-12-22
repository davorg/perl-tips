---
title: "Extract consistent fields from alternative text formats"
feature: "regex-branch-reset"
feature_name: "branch reset capture groups"
perl_version: "5.36"
description: "Learn about branch reset capture groups in Perl. (?|...) restarts capture numbering in each alternative, so alternative input formats can expose their fields..."
date: 2026-12-18
tags: ["regex-branch-reset"]
layout: single
---

A parser may need to accept both a compact record format and a more descriptive legacy format. Ordinary regex alternatives can assign different capture numbers to equivalent fields, forcing downstream code to check which branch matched. Branch-reset groups let each alternative expose those fields through the same numbered captures, so one extraction step can handle both formats.

```perl
use v5.36;

my @records = (
    'alice:7',
    'user=bob; retries=0',
    'carol:12',
    'user=dave; retries=4',
    'user=erin; retries=many',
);

my $record_pattern = qr{
    \A
    (?|
        ([a-z]+) : ([0-9]+)
      | user=([a-z]+); [ ] retries=([0-9]+)
    )
    \z
}x;

for my $record (@records) {
    if ($record =~ $record_pattern) {
        my ($user, $retries) = ($1, $2);
        say "user=$user retries=$retries";
    }
    else {
        say "Rejected: $record";
    }
}

```

Expected output:

```text
user=alice retries=7
user=bob retries=0
user=carol retries=12
user=dave retries=4
Rejected: user=erin; retries=many

```

The branch-reset group `(?|...)`, introduced and stable in Perl 5.10, restarts capture numbering for each alternative. Both alternatives here contain exactly two capturing groups. Consequently, either successful alternative puts the username in `$1` and the retry count in `$2`. The surrounding branch-reset group does not itself capture anything.

The compiled pattern in `$record_pattern` accepts either a compact colon-separated record or a labeled record. The `\A` and `\z` anchors require the entire string to match, preventing a valid-looking substring from hiding trailing junk. With the `/x` modifier, layout whitespace in the pattern is ignored; `[ ]` explicitly requires the space after the semicolon in the labeled format. Usernames are deliberately restricted to lowercase ASCII letters, and retry counts to ASCII digits.

Inside the successful branch, the program immediately copies `$1` and `$2` into descriptive lexical variables. The rejection branch never reads captures. A retry count of zero remains valid because acceptance depends on whether the complete pattern matches, not whether a captured value is true.

Keep the alternatives aligned: corresponding fields need the same capture positions, and each alternative should have the same number of captures. Adding an extra capturing parenthesis to just one format can break that contract. This technique standardizes capture positions; it neither names fields nor validates application rules such as a maximum retry count.

Example tested with Perl 5.36.

## More details

[branch reset capture groups in the Perl documentation](https://perldoc.perl.org/5.36.0/perlre#%28%3F%7Cpattern%29).

[Read the perldelta behind this tip](https://perldoc.perl.org/5.36.0/perl5100delta).
