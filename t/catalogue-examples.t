use v5.36;
use Test::More;
use FindBin;
use JSON::PP qw(decode_json);
use Path::Tiny;
use lib "$FindBin::Bin/../lib";
use PerlTips::Sandbox;

plan skip_all => 'Set PERL_TIPS_CONTAINER_TEST=1 to execute catalogue examples'
    unless $ENV{PERL_TIPS_CONTAINER_TEST};

# These examples check the reviewed behaviour, independently of generated posts.
# Compilation and execution stay in the same restricted runner as article code.
my @examples = (
    ['autodie', <<'CODE', "ready\nexception\n"],
use autodie qw(open close);
my $text = "ready\n";
open my $fh, '<', \$text;
print scalar <$fh>;
close $fh;
my $ok = eval { close $fh; 1 };
say !$ok && ref($@) eq 'autodie::exception' ? 'exception' : 'missed';
CODE
    ['parent', <<'CODE', "hello\n"],
{ package Greeting; sub greet { return 'hello' } }
{ package Welcome; use parent -norequire, 'Greeting'; }
my $object = bless {}, 'Welcome';
say $object->greet;
CODE
    ['regex-branch-reset', <<'CODE', "red=12\nblue=34\n"],
for my $text ('red:12', 'blue=34') {
    if ($text =~ /\A(?|([a-z]+):([0-9]+)|([a-z]+)=([0-9]+))\z/) {
        say "$1=$2";
    }
}
CODE
    ['overloading', <<'CODE', "overloaded\nidentity\noverloaded\n"],
{ package NeverEqual; use overload '==' => sub { 0 }, fallback => 1; }
my $object = bless {}, 'NeverEqual';
say $object == $object ? 'identity' : 'overloaded';
{ no overloading '=='; say $object == $object ? 'identity' : 'overloaded'; }
say $object == $object ? 'identity' : 'overloaded';
CODE
    ['regex-skip-fail', <<'CODE', "fox \"cat\" fox\n"],
my $text = 'cat "cat" cat';
$text =~ s/"[^"]*"(*SKIP)(*FAIL)|cat/fox/g;
say $text;
CODE
    ['match-context', <<'CODE', "alpha |beta| gamma\n"],
my $text = 'alpha beta gamma';
if ($text =~ /beta/p) {
    say join '|', ${^PREMATCH}, ${^MATCH}, ${^POSTMATCH};
}
CODE
    ['universal-does', <<'CODE', "role\nclass\nabsent\n"],
{
    package Report;
    sub DOES ($self, $role) {
        return 1 if $role eq 'Printable';
        return $self->SUPER::DOES($role);
    }
}
my $report = bless {}, 'Report';
say $report->DOES('Printable') ? 'role' : 'absent';
say $report->DOES('Report') ? 'class' : 'absent';
say $report->DOES('Unrelated') ? 'role' : 'absent';
CODE
    ['regex-overloading', <<'CODE', "match\nno match\n"],
{ package ProductCode; use overload qr => sub { qr/\A[A-Z]{2}[0-9]{2}\z/ }, fallback => 1; }
my $pattern = bless {}, 'ProductCode';
for my $text ('AB12', 'bad') { say $text =~ $pattern ? 'match' : 'no match'; }
CODE
    ['nondestructive-transliteration', <<'CODE', "a-b-c\nABC\n"],
my $original = 'a-b-c';
my $copy = $original =~ tr/a-z/A-Z/r;
$copy = $copy =~ tr/-//dr;
say $original;
say $copy;
CODE
    ['octal-character-escapes', <<'CODE', "A2\nmatch\n"],
my $text = "\o{101}2";
say $text;
say $text =~ /\A\o{101}2\z/ ? 'match' : 'absent';
CODE
    ['global-phase', <<'CODE', "START\nRUN\nEND\n"],
BEGIN { say ${^GLOBAL_PHASE} }
say ${^GLOBAL_PHASE};
END { say ${^GLOBAL_PHASE} }
CODE
    ['filehandle-methods', <<'CODE', "first\nsecond\n"],
my $text = "first\nsecond\n";
open my $fh, '<', \$text or die $!;
print $fh->getline;
print $fh->getline;
close $fh or die $!;
CODE
    ['substr-aliases', <<'CODE', "ri\nwi\nbailing toane\n"],
my $text = 'string';
my $part = \substr($text, -4, 2);
say $$part;
$text = 'bailing twine';
say $$part;
$$part = 'oa';
say $text;
CODE
    ['core-function-references', <<'CODE', "3,4\n"],
my $measure = \&CORE::length;
say join ',', map { $measure->($_) } qw(cat Perl);
CODE
    ['computed-loop-labels', <<'CODE', "1:1\ndone\n"],
my $target = 'OUTER';
OUTER: for my $row (1..3) {
    for my $column (1..3) { say "$row:$column"; last $target; }
}
say 'done';
CODE
    ['prototype-attribute', <<'CODE', "3\n"],
sub measure :prototype($) { return $_[0] }
my @items = qw(red green blue);
say measure @items;
CODE
    ['unicode-sentence-boundaries', <<'CODE', "<Hello. >\n<Next!>\n"],
my $text = 'Hello. Next!';
say "<$_>" for split /\b{sb}/, $text;
CODE
    ['list-repetition-assignment', <<'CODE', "42\n"],
my @row = ('skip', 'skip too', 42, 'later');
my $value;
((undef) x 2, $value) = @row;
say $value;
CODE
    ['reordered-format-precision', <<'CODE', "1.250\n"],
say sprintf q{%1$.*2$f}, 1.25, 3;
CODE
    ['readable-lookarounds', <<'CODE', "12\n"],
my $text = '12kg 34lb';
my @weights = $text =~ /\b([0-9]+)(*positive_lookahead:kg\b)/g;
say join ',', @weights;
CODE
    ['unicode-script-extensions', <<'CODE', "no\nyes\n"],
my $mark = chr(0x30FC);
say $mark =~ /\p{sc=Hiragana}/ ? 'yes' : 'no';
say $mark =~ /\p{scx=Hiragana}/ ? 'yes' : 'no';
CODE
    ['unicode-name-property', <<'CODE', "A\nB\n"],
for my $letter (qw(A B)) {
    my $pattern = qr/\p{Name=LATIN CAPITAL LETTER $letter}/;
    say $& if 'AB' =~ $pattern;
}
CODE
    ['modern-version-bundles', <<'CODE', "5\n"],
sub add ($left, $right) { return $left + $right }
say add(2, 3);
CODE
    ['double-diamond', <<'CODE', "alpha\nbeta\n"],
use File::Temp qw(tempdir);
my $directory = tempdir(TMPDIR => 1, CLEANUP => 1);
my @paths;
for my $fixture (['first.txt', "alpha\n"], ['literal|', "beta\n"]) {
    my ($name, $content) = @$fixture;
    my $path = "$directory/$name";
    open my $fh, '>', $path or die $!;
    print {$fh} $content or die $!;
    close $fh or die $!;
    push @paths, $path;
}
{
    local @ARGV = @paths;
    while (my $line = <<>>) { print $line }
}
CODE
);

my $topics = decode_json(path("$FindBin::Bin/../data/topics.json")->slurp_raw);
my %topics = map { $_->{id} => $_ } @$topics;
for my $example (@examples) {
    my ($id, $code, $expected) = @$example;
    my $topic = $topics{$id} // die "Example has no catalogue topic: $id\n";
    my $runtime = $topic->{perl_version};
    my $output = PerlTips::Sandbox->new->check("use v$runtime;\n$code", $runtime);
    is($output, $expected, "$id behaviour on Perl $runtime");
}

done_testing;
