---
title: "Check object roles without requiring a shared class"
feature: "universal-does"
feature_name: "role checks with DOES"
perl_version: "5.36"
description: "Learn about role checks with DOES in Perl. UNIVERSAL::DOES was added in 5.10. Objects inherit a DOES method whose default behaviour follows isa, but a class ..."
date: 2026-12-22
tags: ["universal-does"]
layout: single
---

Application code sometimes needs to ask whether an object supports a particular role without tying that decision to its concrete class. Perl's `UNIVERSAL::DOES`, introduced and stable in Perl 5.10, provides an overridable relationship query. Objects inherit a `DOES` method whose default behavior follows `isa`; a class can extend that answer to advertise additional roles.

```perl
use v5.36;

package Local::Report {
    sub new ($class, $title) {
        return bless { title => $title }, $class;
    }

    sub DOES ($self, $role) {
        return 1 if $role eq 'Printable';
        return $self->SUPER::DOES($role);
    }

    sub render ($self) {
        return "Report: $self->{title}";
    }
}

my $report = Local::Report->new('Quarterly totals');

for my $role ('Printable', 'Local::Report', 'Serializable') {
    my $answer = $report->DOES($role) ? 'yes' : 'no';
    say "$role: $answer";
}

if ($report->DOES('Printable')) {
    say $report->render;
}

```

Expected output:

```text
Printable: yes
Local::Report: yes
Serializable: no
Report: Quarterly totals

```

The program defines its class locally and constructs a report with a title. Its `DOES` override recognizes the application-defined role name `Printable`, returning true without requiring a separate role framework. Here, that name is a relationship label, not a package that supplies methods.

For every other name, the override delegates to `$self->SUPER::DOES($role)`. This fallback matters: it preserves the inherited behavior rather than replacing all relationship checks with a single custom comparison. Consequently, the report recognizes both its advertised printing role and its actual class, while rejecting the unrelated `Serializable` name. The loop uses an explicit list, so the displayed checks always appear in the same order.

The final conditional represents a consumer that cares about a role rather than a concrete class. After checking `DOES`, it invokes `render` to obtain the report text. Another class could advertise the same role while implementing rendering differently.

The important limitation is that this is a convention, not interface enforcement. Returning true from `DOES` does not automatically verify that `render`, or any other required method, exists or behaves correctly. Keep the advertised relationship and its documented method contract consistent, and test both. The fallback also does not add implementation methods; it only answers relationship queries.

The opening `use v5.36;` keeps strictness and warnings enabled and supports the stable syntax used here.

Example tested with Perl 5.36.

## More details

[role checks with DOES in the Perl documentation](https://perldoc.perl.org/5.36.0/perlobj).

[Read the perldelta behind this tip](https://perldoc.perl.org/5.36.0/perl5100delta).
