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
    ['stacked-filetests', <<'CODE', "readable file\nother\n"],
use File::Temp qw(tempdir);
my $dir = tempdir(TMPDIR => 1, CLEANUP => 1);
my $path = "$dir/data.txt";
open my $fh, '>', $path or die $!;
print {$fh} "data\n" or die $!;
close $fh or die $!;
say -f -r $path ? 'readable file' : 'other';
say -f -r $dir ? 'readable file' : 'other';
CODE
    ['field-hashes', <<'CODE', "sample\n1\n0\n"],
use Hash::Util::FieldHash qw(fieldhash);
fieldhash my %labels;
{
    my $object = bless {}, 'Widget';
    $labels{$object} = 'sample';
    say $labels{$object};
    say scalar keys %labels;
}
say scalar keys %labels;
CODE
    ['time-piece', <<'CODE', "2027-01-31\n2027-02-01\n"],
use Time::Piece;
use Time::Seconds qw(ONE_DAY);
my $date = Time::Piece->strptime('2027-01-31', '%Y-%m-%d');
say $date->ymd;
my $tomorrow = $date + ONE_DAY;
say $tomorrow->ymd;
CODE
    ['json-pp', <<'CODE', "{\"count\":3,\"name\":\"Ada\"}\n"],
use JSON::PP;
my $json = JSON::PP->new->canonical;
my $data = $json->decode('{"name":"Ada","count":2}');
$data->{count}++;
say $json->encode($data);
CODE
    ['cpan-meta', <<'CODE', "Example-Dist\n5.010\n"],
use CPAN::Meta;
my $meta = CPAN::Meta->new({
    name => 'Example-Dist', version => '1.23', abstract => 'Example distribution',
    author => ['Example Author'], license => ['perl_5'], dynamic_config => 0,
    generated_by => 'example', release_status => 'stable',
    'meta-spec' => {version => 2, url => 'https://metacpan.org/pod/CPAN::Meta::Spec'},
    prereqs => {runtime => {requires => {perl => '5.010'}}},
});
say $meta->name;
say $meta->effective_prereqs->requirements_for('runtime', 'requires')->requirements_for_module('perl');
CODE
    ['cpan-version-requirements', <<'CODE', "1.5: accepted\n2.1: rejected\n"],
use CPAN::Meta::Requirements;
my $requirements = CPAN::Meta::Requirements->new;
$requirements->add_string_requirement('Example', '>= 1.2, < 2.0');
for my $version ('1.5', '2.1') {
    say "$version: ", $requirements->accepts_module('Example', $version) ? 'accepted' : 'rejected';
}
CODE
    ['version-objects', <<'CODE', "newer\nv1.10.0\n"],
use version;
my $candidate = version->parse('v1.10.0');
my $minimum = version->parse('v1.9.0');
say $candidate > $minimum ? 'newer' : 'older';
say $candidate->normal;
CODE
    ['cooperative-next-method', <<'CODE', "Start,Left,Right,End\n"],
{ package End; sub trace ($self) { return 'End' } }
{ package Left; use parent -norequire, 'End'; use mro 'c3';
  sub trace ($self) { return ('Left', $self->next::method) } }
{ package Right; use parent -norequire, 'End'; use mro 'c3';
  sub trace ($self) { return ('Right', $self->next::method) } }
{ package Start; use parent -norequire, qw(Left Right); use mro 'c3';
  sub trace ($self) { return ('Start', $self->next::method) } }
my $object = bless {}, 'Start';
say join ',', $object->trace;
CODE
    ['regex-introspection', <<'CODE', "regex\na+\ncase-insensitive\n"],
use re qw(is_regexp regexp_pattern);
my $pattern = qr/a+/i;
say is_regexp($pattern) ? 'regex' : 'other';
my ($source, $flags) = regexp_pattern($pattern);
say $source;
say $flags =~ /i/ ? 'case-insensitive' : 'case-sensitive';
CODE
    ['list-util-quantifiers', <<'CODE', "has distinction\nall pass\nempty all is true\n"],
use List::Util qw(any all);
my @scores = (60, 80, 95);
say((any { $_ >= 90 } @scores) ? 'has distinction' : 'none');
say((all { $_ >= 50 } @scores) ? 'all pass' : 'some fail');
say((all { $_ >= 50 } ()) ? 'empty all is true' : 'false');
CODE
    ['list-util-pairs', <<'CODE', "pens=3, pads=2\n"],
use List::Util qw(pairgrep pairmap);
my @stock = (pens => 3, books => 0, pads => 2);
my @available = pairgrep { $b > 0 } @stock;
say join ', ', pairmap { "$a=$b" } @available;
CODE
    ['list-util-uniqstr', <<'CODE', "red,blue,green\n"],
use List::Util qw(uniqstr);
my @labels = qw(red blue red green blue);
say join ',', uniqstr @labels;
CODE
    ['list-util-reductions', <<'CODE', "0,3,8,10\n"],
use List::Util qw(reductions);
my @totals = reductions { $a + $b } 0, 3, 5, 2;
say join ',', @totals;
CODE
    ['list-util-zip-mesh', <<'CODE', "Ada=8\nLin=9\nAda,8,Lin,9\n"],
use List::Util qw(zip mesh);
my @names = qw(Ada Lin);
my @scores = (8, 9);
for my $pair (zip \@names, \@scores) { say join '=', @$pair }
say join ',', mesh \@names, \@scores;
CODE
    ['directory-tree-helpers', <<'CODE', "created\nremoved\n"],
use File::Temp qw(tempdir);
use File::Path qw(make_path remove_tree);
my $directory = tempdir(TMPDIR => 1, CLEANUP => 1);
my $tree = "$directory/reports/2027";
make_path($tree);
say -d $tree ? 'created' : 'missing';
remove_tree("$directory/reports", {error => \my $errors});
die 'cleanup failed' if @$errors;
say -e $tree ? 'still present' : 'removed';
CODE
    ['filehandle-chmod', <<'CODE', "640\n"],
use File::Temp qw(tempdir);
my $directory = tempdir(TMPDIR => 1, CLEANUP => 1);
open my $fh, '>', "$directory/example" or die $!;
print {$fh} "data\n" or die $!;
chmod 0640, $fh or die $!;
my @stat = stat $fh;
die 'stat failed' unless @stat;
printf "%03o\n", $stat[2] & 0777;
close $fh or die $!;
CODE
    ['unicode-numeric-values', <<'CODE', "12\ninvalid\n"],
use Unicode::UCD qw(num);
my $digits = chr(0x0661) . chr(0x0662);
say num($digits);
my $invalid = num('not a number');
say defined $invalid ? $invalid : 'invalid';
CODE
    ['module-true', <<'CODE', "loaded\n"],
use File::Temp qw(tempdir);
my $directory = tempdir(TMPDIR => 1, CLEANUP => 1);
my $path = "$directory/Example.pm";
open my $fh, '>', $path or die $!;
print {$fh} <<'MODULE' or die $!;
use v5.38;
package Local::Example;
sub greeting { return 'loaded' }
();
MODULE
close $fh or die $!;
require $path;
say Local::Example::greeting();
CODE
    ['last-successful-pattern', <<'CODE', "notice: retry\n"],
my $text = 'warning: retry';
if ($text =~ /error/ || $text =~ /warning/) {
    my $pattern = ${^LAST_SUCCESSFUL_PATTERN};
    $text =~ s/$pattern/notice/;
}
say $text;
CODE
    ['locale-collation', <<'CODE', "007A,00E5,00E4,00F6\n"],
use Unicode::Collate::Locale;
my $collator = Unicode::Collate::Locale->new(locale => 'SV');
my @letters = map { chr $_ } (0x00F6, 0x007A, 0x00E4, 0x00E5);
my @sorted = $collator->sort(@letters);
say join ',', map { sprintf '%04X', ord $_ } @sorted;
CODE
    ['module-metadata', <<'CODE', "Local::Sample\n1.23\n"],
use File::Temp qw(tempdir);
use Module::Metadata;
my $directory = tempdir(TMPDIR => 1, CLEANUP => 1);
my $path = "$directory/Example.pm";
open my $fh, '>', $path or die $!;
print {$fh} "package Local::Sample;\nour \$VERSION = '1.23';\n1;\n" or die $!;
close $fh or die $!;
my $info = Module::Metadata->new_from_file($path) or die 'metadata failed';
say join ',', $info->packages_inside;
say $info->version('Local::Sample');
CODE
    ['os-type-mapping', <<'CODE', "linux: Unix\nMSWin32: Windows\ndefinitely_unknown: unknown\n"],
use Perl::OSType qw(os_type);
for my $os (qw(linux MSWin32 definitely_unknown)) {
    my $family = os_type($os);
    say "$os: ", length($family) ? $family : 'unknown';
}
CODE
    ['in-memory-gzip', <<'CODE', "small payload\nround trip\n"],
use IO::Compress::Gzip qw(gzip $GzipError);
use IO::Uncompress::Gunzip qw(gunzip $GunzipError);
my $original = "small payload\n";
my ($compressed, $restored);
gzip \$original => \$compressed, Time => 0, Name => '' or die $GzipError;
gunzip \$compressed => \$restored or die $GunzipError;
print $restored;
say $restored eq $original ? 'round trip' : 'different';
CODE
    ['list-util-product', <<'CODE', "24\n1\n0\n"],
use List::Util qw(product sum0);
say product 2, 3, 4;
say product ();
say sum0 ();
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
