---
title: "Split report paragraphs into sentences without losing punctuation"
feature: "unicode-sentence-boundaries"
feature_name: "Unicode sentence boundaries"
perl_version: "5.36"
description: "Learn about Unicode sentence boundaries in Perl. \\b{sb} is a zero-width Unicode sentence-boundary assertion. Split a fixed single-line paragraph into sentenc..."
date: 2027-01-01
tags: ["unicode-sentence-boundaries"]
layout: single
---

A paragraph in a deployment report may need to become one sentence per display row without losing punctuation. Perl's `\b{sb}` assertion supplies Unicode sentence boundaries for this job. Introduced and stable in Perl 5.22, it is available in the Perl 5.36 program below, which splits a fixed single-line paragraph and cleans up the resulting segments.

```perl
use v5.36;

my $paragraph = 'Deployment finished. Checks passed! Ready for traffic?';
my @sentences = split /\b{sb}/, $paragraph;

say 'Sentences: ', scalar @sentences;

my $number = 0;
for my $sentence (@sentences) {
    $sentence =~ s/\A\s+//;
    $sentence =~ s/\s+\z//;
    next unless length $sentence;

    ++$number;
    say "$number: [$sentence]";
}

```

Expected output:

```text
Sentences: 3
1: [Deployment finished.]
2: [Checks passed!]
3: [Ready for traffic?]

```

The regular expression passed to `split` contains `\b{sb}`, a zero-width Unicode sentence-boundary assertion. It identifies positions between sentences rather than consuming punctuation or other characters. The resulting strings therefore retain their sentence-ending punctuation. Unlike splitting directly on a period, this example also handles the exclamation mark and question mark without listing them as separators.

Sentence boundaries commonly place separating whitespace on the preceding segment. The two substitutions remove leading and trailing whitespace before each sentence is displayed. Here, `\A` anchors the first substitution to the beginning of the string, `\z` anchors the second to its end, and `\s+` matches a run of whitespace. The brackets in the output make the cleaned segment edges visible.

The initial count uses `scalar @sentences` to report how many segments this fixed paragraph produces. The loop then skips any segment that is empty after trimming and numbers the displayed sentences. For this input, all three segments contain text, so the segment count and displayed sentence count agree. If you adapt the program, count after filtering when you need a displayed-sentence total.

Treat `\b{sb}` as a segmentation aid, not a language-aware sentence parser. It can incorrectly split abbreviations such as Mr. Smith. Review its behavior against representative application text before relying on the results for indexing, reports, or user-visible excerpts. Trimming is also a deliberate formatting choice: omit those substitutions when preserving the original whitespace matters.

Example tested with Perl 5.36.

## More details

[Unicode sentence boundaries in the Perl documentation](https://perldoc.perl.org/5.36.0/perlrebackslash).

[Read the perldelta behind this tip](https://perldoc.perl.org/5.36.0/perl5220delta).
