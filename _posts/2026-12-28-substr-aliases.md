---
title: "Read and update a suffix after string growth"
feature: "substr-aliases"
feature_name: "persistent substring references"
perl_version: "5.36"
description: "Learn about persistent substring references in Perl. Since the 5.16 substr lvalue revamp, a reference to substr with a negative offset retains its position r..."
date: 2026-12-28
tags: ["substr-aliases"]
layout: single
---

When a mutable record always ends with a fixed-width status, copying its final characters gives you a snapshot that becomes stale after an append. A persistent reference to `substr` can instead provide a reusable view of the current suffix. This example retains one reference, grows the record, then reads and updates the latest status through that same reference.

```perl
use v5.36;

my $record = 'job=7;state=WAIT';
my $state = \substr($record, -4, 4);

say "Initial state: $$state";

$record .= ';state=HOLD';
say "After append: $$state";
say "Before edit: $record";

$$state = 'DONE';
say "After edit: $record";
say "Current state: $$state";

```

Expected output:

```text
Initial state: WAIT
After append: HOLD
Before edit: job=7;state=WAIT;state=HOLD
After edit: job=7;state=WAIT;state=DONE
Current state: DONE

```

The expression `\substr($record, -4, 4)` takes a reference to an lvalue substring rather than copying its text. The negative offset counts from the end of `$record`, and the length selects four characters. Dereferencing `$state` as `$$state` reads the selected text; assigning through `$$state` replaces that text inside `$record`.

The important behavior appears after `.=` appends another state entry. The reference was created when the suffix was `WAIT`, but its next read produces `HOLD`. Its negative offset remains relative to the current end of the original string. It does not stay attached to the characters that originally occupied that position. Consequently, assigning `DONE` through the same reference changes the newest state while leaving the earlier entry untouched.

This persistent-offset behavior comes from the `substr` lvalue revamp introduced and stable in Perl 5.16. Lvalue `substr` itself is older; the improvement demonstrated here is how a retained reference tracks a negative offset after the string changes length. The program targets Perl 5.36, with strictness and warnings enabled by `use v5.36;`.

Treat the reference as a positional view, not a parser or a reference to a named field. This example deliberately uses four-character state values and equal-length replacement text. If the record format changes or the final state has a different width, the fixed offset and length no longer identify the intended field reliably.

Example tested with Perl 5.36.

## More details

[persistent substring references in the Perl documentation](https://perldoc.perl.org/5.36.0/perlfunc).

[Read the perldelta behind this tip](https://perldoc.perl.org/5.36.0/perl5160delta).
