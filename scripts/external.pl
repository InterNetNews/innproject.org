#!/usr/bin/env perl
# Check the public links collected by check.pl without rebuilding the site.
use strict;
use warnings;
use JSON::PP;

my $file = shift // 'public/external-links.json';
open my $in, '<', $file or die "$file: $!";
my $links = decode_json(do { local $/; <$in> });
die "No external links in $file\n" unless keys %$links;

sub check {
    my ($url) = @_;
    # Use GET since some sites refuse HEAD. Limit redirects and retry
    # transient errors, including timeouts and dropped connections.
    open my $curl, '-|', 'curl', '--disable', '--silent', '--show-error',
      '--globoff', '--proto', '=http,https', '--location', '--max-redirs', 5,
      '--connect-timeout', 5, '--max-time', 15, '--retry', 2,
      '--retry-all-errors', '--retry-max-time', 30,
      '--user-agent', 'INN link checker (+https://innproject.org/)',
      '--output', '/dev/null', '--write-out', '%{http_code}', '--', $url
      or die "Cannot run curl: $!";
    my $code = <$curl>;
    return 'curl ' . ($? >> 8) unless close $curl;
    return if $code =~ /^2/;
    return "HTTP $code";
}

my $failed = 0;
my $count = keys %$links;
$| = 1;
for my $section (qw(Project Manuals Archive)) {
    my @urls = sort grep {
        my $page = $links->{$_};
        my $group
          = $page =~ m{^docs/(current|stable)/} ? 'Manuals'
          : $page =~ m{^docs/[^/]+/} ? 'Archive'
          : 'Project';
        $group eq $section;
    } keys %$links;
    die "No external project links in $file\n"
      if $section eq 'Project' && !@urls;
    next unless @urls;
    printf "### %s (%d %s)\n\n", $section, scalar @urls,
      @urls == 1 ? 'URL' : 'URLs';
    my $issues = 0;
    for my $url (@urls) {
        my $error = check($url);
        next unless $error;
        my $page = $links->{$url};
        $page =~ s{index\.html$}{};
        my $limited = $error =~ /^HTTP (?:401|403|429)$/;
        my $note = $limited ? ' (check manually)' : '';
        printf '* %s%s for <%s> on [/%s](https://innproject.org/%s)' . "\n",
          $error, $note, $url, $page, $page;
        $failed++ if $section eq 'Project' && !$limited;
        $issues++;
    }
    print "All links responded successfully.\n" unless $issues;
    print "\n";
}
print "Checked $count URLs. Project link failures: $failed.\n";
exit($failed ? 1 : 0);
