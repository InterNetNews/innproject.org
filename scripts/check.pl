#!/usr/bin/env perl
# Check the actual deployment tree, including generated aliases and fragments.
use strict;
use warnings;
use File::Find;
use HTML::Parser;
use JSON::PP;
use URI;
use URI::Escape qw(uri_unescape);

my $base = shift or die "Usage: $0 BASE_URL\n";
$base =~ s{/?$}{/};
my $host = URI->new($base)->host;
my (%targets, %seen, %bad, %external);
my ($count, $links);

sub check {
    my ($file, $ref) = @_;
    my $url = URI->new_abs($ref, $base . $file);
    return unless $url->scheme =~ /^https?$/;
    if ($url->host ne $host) {
        # Only collect URLs here. A separate job contacts external sites.
        $url->fragment(undef);
        $external{ $url->as_string }{$file} = 1;
        return;
    }
    $links++;
    my $id = uri_unescape($url->fragment // '');
    $url->fragment(undef);
    $url->query(undef);
    my $path = uri_unescape($url->as_string);

    if ($path !~ s{^\Q$base\E}{}) {
        $bad{"$file links outside the site to $ref"} = 1;
        return;
    }
    $path .= 'index.html' if $path eq '' || $path =~ m{/$};
    $targets{$path}{$id} //= $file;
}

sub inspect {
    my $feed = $_ eq 'public/atom.xml';
    return unless -f $_ && ($feed || /\.html$/);
    (my $file = $_) =~ s{^public/}{};
    $count++ unless $feed;
    my $headings = 0;
    my $lists = 0;
    my $parser = HTML::Parser->new(api_version => 3);
    $parser->xml_mode(1) if $feed;
    $parser->handler(
        start => sub {
            my ($tag, $attr) = @_;
            $lists++ if $tag eq 'ul';
            if ($tag eq 'h1' && ++$headings > 1) {
                $bad{"$file has more than one page title"} = 1;
            }
            $seen{$file}{ $attr->{id} } = 1 if defined $attr->{id};
            # Each manual has its own generated GitHub source link.
            return
              if ($attr->{class} // '') eq 'source' && $file =~ m{^docs/};
            for my $field (qw(href src data-index data-edition)) {
                check($file, $attr->{$field}) if defined $attr->{$field};
            }
        },
        'tagname, attr',
    );
    $parser->handler(end => sub { $lists-- if $_[0] eq 'ul' }, 'tagname');
    $parser->parse_file($_) or die "Cannot parse $_: $!";
    $bad{"$file has unbalanced <ul> tags"} = 1 if $lists;
}
find({ wanted => \&inspect, no_chdir => 1 }, 'public');

sub read_json {
    my ($file) = @_;
    open my $in, '<', $file or die "$file: $!";
    return decode_json(do { local $/; <$in> });
}

my %directives;
for my $file (glob 'public/search/*.json') {
    my ($v) = $file =~ m{/([^/]+)\.json$};
    my $entries = read_json($file);
    die "Empty $file" unless @$entries;
    for my $entry (@$entries) {
        die "Empty document in $file" unless length $entry->[2];
        check("docs/$v/index.html", $entry->[1]);
        for my $term (@{ $entry->[3] }) {
            check("docs/$v/index.html", "$entry->[1]#$term");
        }
    }

    # The comparison fetches these indexes at run time.
    my $groups = read_json("public/search/config/$v.json");
    my $found;
    for my $rows (values %$groups) {
        for my $row (@$rows) {
            check("docs/$v/index.html", $row->{href});
            $directives{ $row->{file} }{ $row->{name} } = 1;
            $found = 1 if $row->{file} eq 'inn.conf';
        }
    }
    die "No inn.conf entries for $v\n" unless $found;
}

# Both sides of a documented rename must occur in the archive.
for my $rule (@{ read_json('data/renames.json') }) {
    my ($before, $after, $names) = @{$rule}{ qw(before after names) };
    for my $file ($before, $after) {
        die "Unknown configuration file $file\n" unless $directives{$file};
    }
    next unless $names;
    for my $old (keys %$names) {
        my $new = $names->{$old};
        die "Unknown $before directive $old\n"
          unless $directives{$before}{$old};
        die "Unknown $after directive $new\n" unless $directives{$after}{$new};
    }
}

for my $path (sort keys %targets) {
    for my $id (sort keys %{ $targets{$path} }) {
        my $source = $targets{$path}{$id};
        if (!-s "public/$path") {
            $bad{"$source links to missing $path"} = 1;
        } elsif ($id ne '' && !$seen{$path}{$id}) {
            $bad{"$source links to missing $path#$id"} = 1;
        }
    }
}
print "Checked $links internal links on $count HTML pages.\n";
die join("\n", sort keys %bad) . "\n" if %bad;

# Prefer a maintained page over a historical manual as the example source.
my %index;
for my $url (sort keys %external) {
    my @files = sort keys %{ $external{$url} };
    my ($page) = grep { !m{^docs/[^/]+/} } @files;
    my ($branch) = grep { m{^docs/(?:current|stable)/} } @files;
    $index{$url} = $page // $branch // $files[0];
}
open my $out, '>', 'public/external-links.json'
  or die "external-links.json: $!";
print {$out} JSON::PP->new->utf8->canonical->pretty->encode(\%index);
close $out or die "external-links.json: $!";
