use strict;
use warnings;
use Test::More;
use GitHub::Release;

{
    package MockHTTP;
    sub get {
        my ($self, $url) = @_;
        return $self->{$url} // die "Unexpected request to $url\n";
    }
}

my $url = "https://github.com/owner/repo";
my $redirect = { status => 302, headers => { location => "$url/releases" } };
my $http = bless {
    "$url/releases/latest" => $redirect,
    "$url/releases" => {
        success => 1,
        content => <<'HTML',
<a href="/owner/repo/releases">Releases</a>
<a href="/owner/repo/releases/tag/pkg%2Fv1.2.3">pkg/v1.2.3</a>
<a href="/owner/repo/releases/tag/pkg/v1.2.2#assets">pkg/v1.2.2</a>
<a href="/owner/repo/releases/tag/v1.0">v1.0</a>
HTML
    },
    "$url/releases/expanded_assets/pkg/v1.2.3" => {
        success => 1,
        content => '<a href="/owner/repo/releases/download/pkg%2Fv1.2.3/file">file</a>',
    },
}, 'MockHTTP';
my $release = GitHub::Release->new(http => $http, http_no_redirect => $http);

eval { $release->get_latest_assets($url) };
like $@, qr/no release found/, 'stop before fetching assets when there is no release';

$redirect->{headers}{location} = "$url/releases/tag/pkg/v1.2.3?preview=1";
is $release->get_latest_tag($url), 'pkg/v1.2.3', 'preserve the full tag in redirects';
is_deeply [$release->get_tags($url)], [qw(pkg/v1.2.3 pkg/v1.2.2 v1.0)], 'parse release links';
is_deeply [$release->get_latest_assets($url)], ["$url/releases/download/pkg%2Fv1.2.3/file"],
    'use the full tag to fetch assets';

done_testing;
