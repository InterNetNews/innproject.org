#!/usr/bin/env perl
# Export the printable pic drawing as a linked Zola template. The trailing
# comments are manual paths. Let dpic keep each link with its shape.
use strict;
use warnings;
use File::Temp qw(tempfile);

my $prefix = '{{ edition | safe }}';
my ($tmp, $path) = tempfile(UNLINK => 1);
open my $pic, '<', 'static/inn.pic' or die "static/inn.pic: $!";
while (<$pic>) {
    if (s/\s+# (man\/\S+)\s*$/\n/) {
        print {$tmp} qq{command "<a href='$prefix$1'>"\n};
        print {$tmp} $_, qq{command "</a>"\n};
    } else {
        print {$tmp} $_;
    }
}
close $tmp or die "$path: $!";

open my $in, '-|', 'dpic', '-v', $path or die "Cannot run dpic: $!";
my $svg = do { local $/; <$in> };
close $in or die "dpic failed\n";

# Retain the geometry and let the page stylesheet set the type and colors.
$svg
  =~ s{.*?viewBox="([^"]+)".*?<g>}{<svg xmlns="http://www.w3.org/2000/svg" viewBox="$1" text-anchor="middle" role="group" aria-labelledby="article-title">
<title id="article-title">How an article moves through INN</title>}s
  or die "Missing SVG header\n";
$svg =~ s{</g></svg>}{</svg>};
$svg =~ s{\s+(?:stroke-width|fill|font-size)="[^"]+"}{}g;
$svg =~ s{>\\f\[CB\](\w+)\\f\[\]<}{ class="daemon">$1<}g;
$svg
  =~ s{Perl or Python}{<a href="${prefix}hook-perl/#The-innd-Perl-Filter">Perl</a> or <a href="${prefix}hook-python/#Writing-an-innd-Filter">Python</a>};
open my $out, '>', 'templates/article.svg.html'
  or die "templates/article.svg.html: $!";
print {$out} "{# Edit static/inn.pic and run make diagram. #}\n", $svg;
close $out or die "templates/article.svg.html: $!";
