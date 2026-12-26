---
title: "Distinguish startup, runtime, and shutdown in diagnostic messages"
feature: "global-phase"
feature_name: "interpreter phase inspection"
perl_version: "5.36"
description: "Learn about interpreter phase inspection in Perl. ${^GLOBAL_PHASE} reports the interpreter phase, such as START in BEGIN, RUN during ordinary execution and E..."
date: 2026-12-26
tags: ["global-phase"]
layout: single
---

Startup and shutdown messages can be misleading when the same reporting routine is called during compilation, normal processing, and cleanup. Instead of guessing from a caller's label, include the interpreter's current phase in each diagnostic. Perl's `${^GLOBAL_PHASE}`, introduced and stable in Perl 5.14, provides that information. This Perl 5.36 example uses well-defined hooks to distinguish startup, ordinary execution, and shutdown without maintaining a separate phase flag.

```perl
use v5.36;

sub report_phase ($event) {
    say "$event: ${^GLOBAL_PHASE}";
}

BEGIN {
    report_phase('Startup hook');
}

my @jobs = ('validate', 'summarize');
for my $job (@jobs) {
    report_phase("Job $job");
}

END {
    report_phase('Shutdown hook');
}

```

Expected output:

```text
Startup hook: START
Job validate: RUN
Job summarize: RUN
Shutdown hook: END

```

The program starts with `use v5.36;`, keeping strict checking and warnings enabled. The `report_phase` subroutine prints an application event alongside `${^GLOBAL_PHASE}`. Defining the subroutine before the `BEGIN` block makes it available when that block executes during compilation. No runtime initialization is needed by the reporting subroutine.

The first call happens inside `BEGIN`, so the reported interpreter phase is `START`. The loop then processes two fixed job names during ordinary execution. Both calls report `RUN`, even though their application labels differ. Finally, the `END` block reports `END` as the interpreter performs normal shutdown. The fixed inputs and ordered calls make the output deterministic.

This separation is useful in diagnostics: the event label tells you what your application was doing, while `${^GLOBAL_PHASE}` supplies the interpreter's lifecycle context. Reusing the same reporting subroutine also shows that the value reflects when the call happens, not where the subroutine was defined.

Do not treat `${^GLOBAL_PHASE}` as the name of the currently executing special block. In particular, `UNITCHECK` can execute in different interpreter phases depending on when its compilation unit is loaded. These three hooks deliberately avoid that ambiguity. Keep application progress labels separate from phase values, and use this variable for observation rather than as a replacement for explicit initialization and cleanup.

Example tested with Perl 5.36.

## More details

[interpreter phase inspection in the Perl documentation](https://perldoc.perl.org/5.36.0/perlvar).

[Read the perldelta behind this tip](https://perldoc.perl.org/5.36.0/perl5140delta).
