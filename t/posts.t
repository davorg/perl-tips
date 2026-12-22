use v5.36;
use Test::More;
use FindBin;
use lib "$FindBin::Bin/../lib";
use Path::Tiny;
use PerlTips::Generator;

# Check the current articles too, so manual prose edits cannot reintroduce
# variable/emphasis or operator/table bugs unnoticed by the regular checks.
my $posts_directory = path("$FindBin::Bin/../_posts");
my @posts = sort { $a cmp $b } $posts_directory->children(qr/\.md$/);
plan skip_all => 'No posts to check' unless @posts;
for my $post (@posts) {
    subtest $post->basename => sub {
        my $text = $post->slurp_utf8;
        my ($body) = $text =~ /\A---\r?\n.*?^---\r?\n(.*)\z/ms;
        ok(defined($body), 'article body follows front matter');
        return unless defined $body;
        # Link URLs need percent-encoding rather than prose/code-span rules.
        my $details;
        ($body, $details) = split /^## More details\s*$/m, $body, 2;
        $body =~ s/^```(?:perl|text)\s*\n.*?^```[ \t]*$//msg;
        my $ok = eval { PerlTips::Generator::_check_prose_format($body, 'Post prose'); 1 };
        ok($ok, 'inline Perl syntax is protected from Markdown') or diag $@;
        ok(defined($details) && $details =~ /\S/, 'documentation links are present');
        for my $line (grep /\S/, split /\r?\n/, $details // '') {
            my ($url) = $line =~ /^\[[^\]\r\n]+\]\((https?:\/\/[^\r\n]+)\)\.$/;
            ok(defined($url), 'documentation link has intact Markdown syntax');
            next unless defined $url;
            my $encoded = eval { PerlTips::Generator::_markdown_url($url) };
            is($@, '', 'URL does not contain Markdown backslash escapes');
            is($url, $encoded, 'URL uses percent-encoding for Markdown-sensitive characters');
        }
    };
}

done_testing;
