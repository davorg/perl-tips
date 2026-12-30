---
title: "Choose which enclosing loop to exit at runtime"
feature: "computed-loop-labels"
feature_name: "computed loop control labels"
perl_version: "5.36"
description: "Learn about computed loop control labels in Perl. next, last and redo accept expressions that compute a target label at runtime. Use a scalar label variable ..."
date: 2026-12-30
tags: ["computed-loop-labels"]
layout: single
---

Nested processing sometimes needs two kinds of early exit: abandon the remaining rows in the current batch, or stop processing batches altogether. Duplicating the exit logic across separate branches can obscure that policy. Perl lets `last` take a scalar containing the destination label, so one exit statement can select the appropriate enclosing loop at runtime.

```perl
use v5.36;

BATCH: for my $batch (1 .. 3) {
    ROW: for my $row (1 .. 3) {
        if ($row == 2) {
            my $target = $batch == 2 ? 'BATCH' : 'ROW';
            say "Stopping $target at batch $batch, row $row";
            last $target;
        }

        say "Processed batch $batch, row $row";
    }

    say "Finished batch $batch";
}

say 'Done';

```

Expected output:

```text
Processed batch 1, row 1
Stopping ROW at batch 1, row 2
Finished batch 1
Processed batch 2, row 1
Stopping BATCH at batch 2, row 2
Done

```

The program labels its outer loop `BATCH` and its inner loop `ROW`. Both loops have fixed ranges, so execution is bounded even without an early exit. Each batch processes its first row normally. At the second row, the conditional operator `?:` chooses a label name and stores it in the scalar `$target`.

For batch one, `$target` contains the string `'ROW'`. The statement `last $target;` resolves that name at runtime and exits the inner loop. Execution resumes after that loop, so the program prints the batch-completion message before starting batch two. The label names a loop, not an individual iteration: leaving `ROW` skips all remaining rows in that batch.

For batch two, `$target` contains `'BATCH'`. The same statement now exits the outer loop. Consequently, neither the completion message for batch two nor any processing for batch three occurs. The final `say` runs after the outer loop has ended.

Computed labels were introduced in Perl 5.18 and have been stable since that release. Perl 5.36 also permits expressions that compute target labels with `next` and `redo`; this example deliberately uses only `last` to keep the exit behavior clear.

A computed label must identify an actual enclosing loop label. Keep possible values constrained to known names rather than accepting arbitrary input. For a single fixed destination, a literal label is simpler; runtime selection is useful when one decision point genuinely needs multiple enclosing-loop destinations.

Example tested with Perl 5.36.

## More details

[computed loop control labels in the Perl documentation](https://perldoc.perl.org/5.36.0/perlsyn).

[Read the perldelta behind this tip](https://perldoc.perl.org/5.36.0/perl5180delta).
