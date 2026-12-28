package GitHub::Release 0.001;
use v5.24;
use warnings;
use experimental qw(lexical_subs signatures);

sub new ($class, %argv) {
    my $http_tinyish = sub (%argv) {
        require HTTP::Tinyish;
        HTTP::Tinyish->new(%argv);
    };
    my $http = $argv{http} || $http_tinyish->(verify_SSL => 1);
    my $http_no_redirect = $argv{http_no_redirect} || $http_tinyish->(verify_SSL => 1, max_redirect => 0);
    bless { http => $http, http_no_redirect => $http_no_redirect }, $class;
}

sub get_tags ($self, $url) {
    $url = "$url/releases";
    my $res = $self->{http}->get($url);
    if (!$res->{success}) {
        die "$res->{status}, $url\n";
    }
    my @href = $res->{content} =~ m{ href="(.+?)" }xgi;
    map { m{/releases/tag/([^/]+)} ? $1 : () } @href;
}

sub get_assets ($self, $url, $tag) {
    $url = "$url/releases/expanded_assets/$tag";
    my $res = $self->{http}->get($url);
    if (!$res->{success}) {
        die "$res->{status}, $url\n";
    }
    my @href = $res->{content} =~ m{ href="(.+?)" }xgi;
    map { m{^https} ? $_ : "https://github.com$_" } grep { m{/releases/download/} } @href;
}

sub get_latest_tag ($self, $url) {
    $url = "$url/releases/latest";
    my $res = $self->{http_no_redirect}->get($url);
    if ($res->{status} !~ /^3/) {
        die "$res->{status}, $url\n";
    }
    my $loc = $res->{headers}{location};
    (split /\//, $loc)[-1];
}

sub get_latest_assets ($self, $url) {
    my $tag = $self->get_latest_tag($url);
    $self->get_assets($url, $tag);
}

1;
