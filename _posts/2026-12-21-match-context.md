---
title: "Preserve surrounding text when redacting matched ticket identifiers"
feature: "match-context"
feature_name: "preserved regex match context"
perl_version: "5.36"
description: "Learn about preserved regex match context in Perl. ${^PREMATCH}, ${^MATCH} and ${^POSTMATCH} expose the text before, within and after a successful /p match. ..."
date: 2026-12-21
tags: ["match-context"]
layout: single
---

Extracting a ticket identifier from a message is straightforward, but a redaction report often needs the surrounding text too. You may also need another regex check before assembling the result. Perl's `${^PREMATCH}`, `${^MATCH}` and `${^POSTMATCH}` let you obtain all three pieces directly, then save them before continuing.

```perl
use v5.36;

my @messages = (
    'Urgent: investigate TKT-4821 before lunch.',
    'Please archive TKT-7302 after review.',
);

for my $message (@messages) {
    if ($message =~ /\bTKT-\d+\b/p) {
        my ($before, $ticket, $after) =
            (${^PREMATCH}, ${^MATCH}, ${^POSTMATCH});

        my $priority = $before =~ /\AUrgent:/ ? 'high' : 'normal';
        my $redacted = $before . '[ticket]' . $after;

        say "Ticket: $ticket";
        say "Priority: $priority";
        say "Redacted: $redacted";
        say '';
    }
}

```

Expected output:

```text
Ticket: TKT-4821
Priority: high
Redacted: Urgent: investigate [ticket] before lunch.

Ticket: TKT-7302
Priority: normal
Redacted: Please archive [ticket] after review.


```

The pattern locates a ticket identifier using word boundaries and decimal digits. After a successful match, `${^PREMATCH}` contains the text before the identifier, `${^MATCH}` contains the complete matched identifier, and `${^POSTMATCH}` contains everything after it. These variables were introduced and stable in Perl 5.10.

The list assignment immediately copies all three values into ordinary lexical variables. That placement matters: read or copy the match-context variables before another match changes them. Here, the subsequent priority check performs another regex match against `$before`. Building the redacted message from the saved copies keeps it independent of that later matching activity.

Concatenation with `.` joins the saved prefix, the replacement marker, and the saved suffix. Spaces and punctuation outside the identifier remain intact, without adding capture groups merely to recover surrounding text. The successful-match branch also ensures the program does not process match context when no ticket was found.

The `/p` modifier is shown for compatibility with the feature's original behavior. From Perl 5.20 onward, `/p` is ignored because these variables are available regardless. It does not speed up matching on Perl 5.36. Modern Perl also no longer imposes the former global copying penalty associated with `$&`, `` $` `` and `$'`.

This program handles only the first ticket in each message. It deliberately recognizes the stated ticket format rather than attempting general identifier detection.

Example tested with Perl 5.36.

## More details

[preserved regex match context in the Perl documentation](https://perldoc.perl.org/5.36.0/perlvar).

[Read the perldelta behind this tip](https://perldoc.perl.org/5.36.0/perl5100delta).
