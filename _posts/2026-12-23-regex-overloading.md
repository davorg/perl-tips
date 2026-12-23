---
title: "Let objects supply reusable patterns for regex matching"
feature: "regex-overloading"
feature_name: "regular expression conversion for objects"
perl_version: "5.36"
description: "Learn about regular expression conversion for objects in Perl. The qr overload hook lets an object supply a compiled regular expression when it is interpolat..."
date: 2026-12-23
tags: ["regex-overloading"]
layout: single
---

When several callers need the same matching rule, passing around an object can keep that rule together with its implementation. But callers should not have to know which field holds its regular expression. Perl's regular-expression conversion hook lets an object work directly with `=~` and inside a larger pattern. This example packages a ticket-identifier rule, then uses it both to search text and to validate a complete string.

```perl
use v5.36;

{
    package Local::TicketPattern;
    use overload 'qr' => 'as_regex', fallback => 1;

    sub new {
        my ($class) = @_;
        return bless { regex => qr/TKT-[0-9]{4}/ }, $class;
    }

    sub as_regex {
        my ($self) = @_;
        return $self->{regex};
    }
}

my $ticket = Local::TicketPattern->new;
my $whole_ticket = qr/\A(?:$ticket)\z/;

my @samples = (
    'TKT-1042',
    'note: TKT-1042 found',
    'TKT-42',
);

for my $text (@samples) {
    my $contains = ($text =~ $ticket) ? 'yes' : 'no';
    my $whole = ($text =~ $whole_ticket) ? 'yes' : 'no';
    printf "%s: contains=%s; whole=%s\n", $text, $contains, $whole;
}

```

Expected output:

```text
TKT-1042: contains=yes; whole=yes
note: TKT-1042 found: contains=yes; whole=no
TKT-42: contains=no; whole=no

```

The package registers its regular-expression conversion with `use overload 'qr' => 'as_regex', fallback => 1;`. The `qr` entry names the conversion hook; `as_regex` returns the compiled pattern stored by the constructor. This hook was introduced and stable in Perl 5.12, although operator overloading itself is older.

The first match uses `$text =~ $ticket` directly. Perl obtains a regular expression from the object through the hook, so callers do not need to retrieve its internal pattern. Because that pattern has no anchors, it finds a ticket identifier anywhere in the text.

The second match uses `$whole_ticket`, built by interpolating `$ticket` into `qr/\A(?:$ticket)\z/`. Interpolation also invokes the hook. The surrounding `(?:...)` groups the supplied pattern, while `\A` and `\z` require the entire string to match. Consequently, the sentence containing a valid identifier passes the containment check but fails the whole-string check.

The hook returns a `qr//` value, not pattern text. Keeping compilation inside the object gives callers a consistent matching interface without exposing the storage layout. The method needs only its object argument here and ignores any additional overload arguments.

The example deliberately recognizes only the uppercase prefix followed by four ASCII digits. Its containment check does not impose token boundaries, so it can also match within longer text or identifiers. Choose anchoring according to the caller's validation requirements. `use v5.36;` keeps strictness and warnings enabled; no experimental feature is needed.

Example tested with Perl 5.36.

## More details

[regular expression conversion for objects in the Perl documentation](https://perldoc.perl.org/5.36.0/overload).

[Read the perldelta behind this tip](https://perldoc.perl.org/5.36.0/perl5120delta).
