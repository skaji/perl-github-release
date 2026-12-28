use strict;
use warnings;
use Test::More;
use GitHub::Release;

my $release = GitHub::Release->new;

my @tag = $release->get_tags("https://github.com/skaji/remote-pbcopy");
diag explain \@tag;

my @asset = $release->get_assets("https://github.com/skaji/remote-pbcopy", $tag[1]);
diag explain \@asset;

my $tag = $release->get_latest_tag("https://github.com/skaji/remote-pbcopy");
diag $tag;

@asset = $release->get_latest_assets("https://github.com/skaji/remote-pbcopy");
diag explain \@asset;

pass "ok";

done_testing;
