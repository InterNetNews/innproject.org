#!/usr/bin/env perl
# Read INN documentation directly from Git, without checking out or executing
# any of the old distributions. Zola supplies the layout for every edition.
use strict;
use warnings;
use utf8;
use Encode qw(decode FB_CROAK);
use File::Path qw(make_path remove_tree);
use File::Temp qw(tempfile);
use HTML::Entities qw(encode_entities decode_entities);
use IPC::Open2;
use JSON::PP;

package INN::Pod {
    use parent 'Pod::Simple::XHTML';

    # The default man page resolver uses an external site and drops the
    # section. For INN manuals, generate the same fragment as a local POD link.
    sub resolve_man_page_link {
        my ($self, $to, $section) = @_;
        my $url = $self->{inn_man_url}->($to);
        return $self->SUPER::resolve_man_page_link($to, $section)
          unless defined $url;
        return $url unless defined $section;
        return $url . $self->resolve_pod_page_link(undef, $section);
    }
}

my ($repo, $remote) = @ARGV;
die "Usage: $0 INN_CHECKOUT REMOTE\n" unless defined $remote;
my @git = ('git', '-C', $repo);
my $json = JSON::PP->new->canonical->allow_nonref;
my %guides = (
    readme          => 'Overview', install => 'Installation',
    checklist       => 'Installation checklist',
    faq             => 'Frequently asked questions', news => 'Release notes',
    'external-auth' => 'External authentication',
    'hook-perl'     => 'Perl hooks',
    'hook-python'   => 'Python hooks', hacking => 'Developer guide',
    license         => 'License', contributors => 'Contributors',
);
my %sections = (
    1     => 'User commands', 3 => 'Library functions', '3z' => 'DBZ library',
    '3pm' => 'Perl modules',
    5     => 'Configuration and file formats', 8 => 'Server administration',
);
my %embedded = (
    delayer => 'backends/delayer.in', 'send-uucp' => 'backends/send-uucp.in',
    'perl-nocem'         => 'control/perl-nocem.in',
    pgpverify            => 'control/pgpverify.in',
    mailpost             => 'frontends/mailpost.in',
    INN__Config          => 'perl/INN/Config.pm.in',
    INN__Utils__Shlock   => 'perl/INN/Utils/Shlock.pm.in',
    INN__ovsqlite_client => 'perl/INN/ovsqlite_client.pm',
);

sub capture {
    open my $in, '-|', @_ or die "Cannot start @_: $!";
    my $text = do { local $/; <$in> };
    close $in or die "Failed: @_\n";
    return $text;
}

sub write_file {
    my ($file, $text) = @_;
    open my $out, '>:encoding(UTF-8)', $file or die "$file: $!";
    print {$out} $text;
    close $out or die "$file: $!";
}

sub as_text {
    my ($bytes) = @_;
    # Several early releases used Latin-1 without a declaration.
    return
      eval { decode('UTF-8', $bytes, FB_CROAK | Encode::LEAVE_SRC) }
      // decode('ISO-8859-1', $bytes);
}

sub read_data {
    my ($name) = @_;
    open my $in, '<', "data/$name.json" or die "$name: $!";
    return decode_json(do { local $/; <$in> });
}

my $versions = read_data('versions');
my %announcements = map { $_->{version} => $_ } @{ read_data('news') };
my $latest = $versions->{releases}[0];
my @editions = (@{ $versions->{releases} }, 'stable', 'current');
my (%files, %commit, %pages);
my (%upgrades, %included_upgrades);
my $pid = open2(my $out, my $in, @git, 'cat-file', '--batch');

sub blob {
    my ($v, $path) = @_;
    print {$in} "$files{$v}{$path}\n";
    my $header = <$out>;
    die "Missing $v $path" unless $header =~ / blob (\d+)$/;
    my $size = $1;
    read($out, my $bytes, $size) == $size or die "Short read: $path";
    <$out>;    # terminating newline
    return $bytes;
}

sub inventory {
    my ($v) = @_;
    my $ref
      = exists $versions->{$v}
      ? "refs/remotes/$remote/$versions->{$v}"
      : "refs/tags/$v";
    chomp($commit{$v}
        = capture(@git, 'rev-parse', '--verify', "$ref^{commit}"));
    my $tree = capture(@git, 'ls-tree', '-r', $commit{$v});
    while ($tree =~ /^100\d+ blob (\w+)\t(.+)$/mg) {
        $files{$v}{$2} = $1;
    }
    my $file = $files{$v};
    my $docs = $pages{$v} = {};
    for my $name (
        qw(
            README INSTALL NEWS CHANGES HACKING LICENSE COPYRIGHT
            CONTRIBUTORS doc/FAQ
        )
    ) {
        next unless $file->{$name};
        (my $key = lc $name) =~ s{^doc/}{};
        $key = 'license' if $key eq 'copyright';
        $key = 'news' if $key eq 'changes';
        $docs->{$key} //= $name;
    }

    # The section number comes from the build rules for this revision.
    # Some trees contain both a generated roff file and its original POD.
    my %section;
    for my $rules ('doc/man/Makefile', 'doc/pod/Makefile', 'doc/documents.am')
    {
        next unless $file->{$rules};
        my $text = blob($v, $rules);
        $text =~ s/\\\n/ /g;
        while (
            $text
            =~ /^(?:SEC\w+|MAN\w+|pod_man\d+|embedded_manuals)\s*=\s*(.+)$/mg
        ) {
            my $list = $1;
            while (
                $list
                =~ m{(?:^|\s)(?:(?:doc|\.\.)/man/)?([\w.-]+)\.([1358](?:pm|z)?)\b}g
            ) {
                $section{$1} = $2;
            }
        }
    }
    for my $path (sort keys %$file) {
        next unless $path =~ m{^doc/(?:man/)?([\w.-]+)\.([1358](?:pm|z)?)$};
        $docs->{"man/$1.$2"} = $path;
        $section{$1} //= $2;
    }
    $docs->{'man/dbz.3z'} = 'dbz/dbz.3z' if $file->{'dbz/dbz.3z'};
    for my $name (sort keys %embedded) {
        my $path = $embedded{$name};
        next unless $section{$name} && $file->{$path};
        next unless blob($v, $path) =~ /^=head1 NAME/m;
        $docs->{"man/$name.$section{$name}"} = $path;
    }
    # Contributed scripts have no entries in the manual build rules.
    # INN 2.3 shipped tunefeed without the later .in suffix.
    for my $path (sort keys %$file) {
        next unless $path =~ m{^contrib/([\w-]+)(?:\.in)?$};
        my $name = $1;
        next unless blob($v, $path) =~ /^=head1 NAME/m;
        $docs->{"contrib/$name"} = $path;
    }
    for my $path (sort keys %$file) {
        next unless $path =~ m{^(?:doc/pod/([\w.-]+)|(readme))\.pod$};
        my $name = $1 // $2;
        my $key = $name;
        if (!$guides{$name}) {
            die "Unknown manual section: $v $path\n" unless $section{$name};
            $key = "man/$name.$section{$name}";
        }
        $docs->{$key} = $path;
    }
    die "Missing manuals for $v"
      unless $docs->{'man/innd.8'} && $docs->{'man/inn.conf.5'};
}

sub title {
    my ($key) = @_;
    return $guides{$key} if exists $guides{$key};
    $key =~ s{^(?:man|contrib)/}{};
    $key =~ s/__/::/g;
    $key =~ s/\.([1358](?:pm|z)?)$/($1)/;
    return $key;
}

# doc/FAQ is a Usenet digest. Replace the posting instructions and static
# contents with site navigation. Keep the original question numbers and
# Eyrie fragment names, including gaps where questions have been retired.
sub render_faq {
    my ($v, $bytes, $search) = @_;
    my (undef, $contents, @topics) = split /^-{30}\n\nSubject: /m,
      as_text($bytes);
    die "Missing FAQ contents in $v\n"
      unless @topics && $contents =~ /^Contents\n/;

    push @$search,
      ["$guides{faq} (FAQ)", 'faq/', 'Russ Allbery’s INN 2.x FAQ', []];
    my (@sections, %seen);
    for my $topic (@topics) {
        my ($subject, $body) = split /\n\n/, $topic, 2;
        die "Bad FAQ subject in $v: $subject\n"
          unless defined $body && $subject =~ /^(\d+)(\.\d+)?\. /;
        my ($section, $question) = ($1, $2);
        my $id = 'S' . $section . ($question // '');
        die "Duplicate FAQ subject in $v: $subject\n" if $seen{$id}++;
        my $title = encode_entities($subject);
        my $html = '';
        for my $para (split /\n\n+/, $body) {
            chomp $para;
            $para = encode_entities($para);
            if ($para =~ /^(?:    |\t)/) {
                $html .= qq{<pre class="plain">$para</pre>\n};
            } else {
                $para =~ s{\b(see )(\d+\.\d+)\b}{$1<a href="#S$2">$2</a>}gi;
                $html .= "<p>$para</p>\n";
            }
        }
        $body =~ s/\s+/ /g;
        $body =~ s/^ | $//g;
        push @$search, ["FAQ $subject", "faq/#$id", $body, []];
        if (!$question) {
            push @sections, {
                id    => $id, intro  => qq{<h2 id="$id">$title</h2>\n$html},
                links => '', answers => '',
            };
            next;
        }
        die "Missing parent section in $v: $subject\n"
          unless @sections && $sections[-1]{id} eq "S$section";
        $sections[-1]{links} .= qq{<li><a href="#$id">$title</a></li>\n};
        $sections[-1]{answers} .= qq{<h3 id="$id">$title }
          . qq{<a class="anchor" href="#$id" aria-label="Permalink">#</a></h3>\n$html};
    }
    return join '',
      map { $_->{intro} . "<ul>\n" . $_->{links} . "</ul>\n" . $_->{answers} }
      @sections;
}

sub render {
    my ($v, $key, $search) = @_;
    my $path = $pages{$v}{$key};
    my $bytes = blob($v, $path);

    # Resolve both explicit POD links and plain references in this edition.
    my $prefix = $key =~ m{^man/} ? '../' : '../man/';
    $prefix = '../../man/' if $key =~ m{^contrib/};
    my $man_url = sub {
        my ($page) = @_;
        $page =~ s/\((\w+)\)$/.$1/ or return;
        $page =~ s/::/__/g;
        return unless exists $pages{$v}{"man/$page"};
        return "$prefix$page/";
    };

    my $html = '';
    if ($path eq 'doc/FAQ') {
        $html = render_faq($v, $bytes, $search);
    } elsif ($path =~ /\.(?:[1358]|3z)$/) {
        my ($tmp, $filename) = tempfile(UNLINK => 1);
        print {$tmp} $bytes;
        close $tmp or die $!;
        $html = as_text(capture('mandoc', '-Thtml', '-Ofragment', $filename));
        $html =~ s{^.*?<main\b[^>]*>|</main>.*$}{}gs;
        # Older mandoc uses a div with h1 sections. Reserve h1 for the
        # page title and use h2 for sections on both versions.
        if ($html =~ /<h1\b/) {
            $html =~ s{(</?h)([12])\b}{$1 . ($2 + 1)}ge;
        }
        $html =~ s{<table class="(?:head|foot)">.*?</table>}{}gs;
    } elsif ($path =~ /\.(?:pod|in|pm)$/ || $key =~ m{^contrib/}) {
        # Older thdexpire POD sends FILES to MetaCPAN.
        if ($key eq 'contrib/thdexpire') {
            $bytes =~ s{L<FILES>}{L<"FILES">}g;
        }
        my $pod = INN::Pod->new;
        $pod->{inn_man_url} = $man_url;
        $pod->html_header('');
        $pod->html_footer('');
        $pod->html_h_level(2);
        $pod->anchor_items(1);
        # Recover from unclosed lists and numeric terms in older manuals.
        $pod->no_errata_section(1) if $v =~ /^2\.[345]\./;
        $pod->output_string(\$html);
        $pod->parse_string_document($bytes);
    } else {
        return
          '<pre class="plain">'
          . encode_entities(as_text($bytes))
          . '</pre>';
    }
    die "Empty manual: $v $path" unless $html =~ /\S/;

    # Fix stale section names and cross-document references in the archive.
    if ($v =~ /^2\.[34]\./ && $key eq 'install') {
        $html
          =~ s/#Creating-the-Article-Spool"/#Creating-the-Article-Spool-CNFS-only"/g;
        $html
          =~ s/#Processing-Control-Messages"/#Processing-Newsgroup-Control-Messages"/g;
    }
    if ($v =~ /^2\.4\./ && $key eq 'news') {
        $html =~ s{href="#CANCEL-FEEDS"}{href="../man/innd.8/#CANCEL-FEEDS"}g;
        $html
          =~ s{href="#(Changes-to-Perl-Authentication[^"]+)"}{href="../hook-perl/#$1"}g;
        $html
          =~ s{href="#(Changes-to-Python-Authentication[^"]+)"}{href="../hook-python/#\U$1\E"}g;
    }

    # Leave examples and existing links alone when linking plain text.
    # Match the full Perl module name so a suffix cannot link on its own.
    my $name = qr/[\w.-]+(?:::[\w.-]+)*/;
    $html =~ s{
        (?: <pre\b.*?</pre> | <code\b.*?</code> | <a\b.*?</a> | <[^>]+> )
        (*SKIP)(*F)
      | (?<![\w.-]) (?<!::) ($name\([1358](?:pm|z)?\))
    }{
        my $url = $man_url->($1);
        defined $url ? qq{<a href="$url">$1</a>} : $1
    }gsex;
    return $html;
}

sub plain {
    my ($html) = @_;
    $html =~ s/<[^>]*>/ /g;
    $html = decode_entities($html);
    $html =~ s/\s+/ /g;
    $html =~ s/^ | $//g;
    return $html;
}

# The current branch's policy records support independently of the
# archived release tags. A final release date is not a support deadline.
sub support_table {
    my $policy = as_text(blob('current', 'SECURITY.md'));
    my @rows;
    for my $line (split /\n/, $policy) {
        next
          unless $line =~ /^\|\s*(?:\Q$versions->{current}\E|\d+\.\d+)\s*\|/;
        my (undef, $branch, undef, $first, $last, $support) = split /\s*\|\s*/,
          $line;
        die "Unknown security support in $line\n"
          unless $support =~ /^:(white_check_mark|x):(?: \((.*)\))?$/;
        my $label = $1 eq 'x' ? 'End of life' : 'Supported';
        $label .= " $2" if defined $2;
        my $current = $branch eq $versions->{current};
        my ($first_date, $first_tag)
          = $first =~ /^(\d{4}-\d\d-\d\d) \(([\d.]+)\)$/;
        my ($last_date, $last_tag)
          = $last =~ /^(\d{4}-\d\d-\d\d) \(([\d.]+)\)$/;

        if (!$current) {
            if ($last eq 'not announced') {
                ($last_tag)
                  = grep { /^\Q$branch\E(?:\.|$)/ } @{ $versions->{releases} };
                $last_date = $announcements{$last_tag}{date} if $last_tag;
            }
            die
              "Missing release data for $branch in SECURITY.md or site data\n"
              unless $first_tag
              && $last_tag
              && $last_date
              && $pages{$first_tag}
              && $pages{$last_tag};
        }
        push @rows, {
            branch     => $branch, first => $first_tag,
            first_date => $first_date,
            last       => $last_tag, last_date => $last_date,
            support    => $label,
        };
    }
    for my $branch ($versions->{current}, $versions->{stable}) {
        die "Missing $branch in SECURITY.md\n"
          unless grep { $_->{branch} eq $branch } @rows;
    }
    write_file('data/html/support.json', $json->encode(\@rows));
}

# Index the names printed in the definition lists, since POD and
# mandoc generate different IDs for the same option. Preserve the actual
# ID for links, including suffixes on repeated names in readers.conf.
sub directives {
    my ($key, $html) = @_;
    return unless $key =~ m{^man/([\w.-]+\.conf|ovdb|ovsqlite)\.5$};
    my $file = $1;
    $file .= '.conf' unless $file =~ /\.conf$/;

    my ($section, $depth) = ('', 0);
    my @rows;
    while (
        $html
        =~ m{<h2\b[^>]* id="([^"]+)"|<(/?)dl\b|<dt id="([^"]+)">(.*?)</dt>}gs
    ) {
        my ($heading, $close, $id, $label) = ($1, $2, $3, $4);
        if (defined $heading) {
            $section = $heading;
            next;
        }
        if (defined $close) {
            $depth += $close ? -1 : 1;
            next;
        }
        # Exclude method names, file lists, nested values and access
        # flags. The log and program options are nested under res.
        next if $section =~ /^(?:FILES|STORAGE[-_]METHODS)$/;
        my $name = plain($label);
        $name =~ s/\s*:.*//;
        next unless $name =~ /^[a-z][a-z0-9_-]*$/;
        next
          if $depth > 1
          && !($file eq 'readers.conf' && $name =~ /^(log|program)$/);
        my $scope = '';
        if ($file eq 'readers.conf' && $section =~ /^(AUTH|ACCESS)-GROUP/) {
            $scope = lc $1;
        }
        push @rows, {
            name => $name, file => $file, scope => $scope,
            href => "$key/#$id",
        };
    }
    return @rows;
}

sub configuration {
    my ($v, $rows) = @_;
    my (%letters, %seen);
    for my $row (
        sort {
            $a->{name} cmp $b->{name}
              || $a->{file} cmp $b->{file}
              || $a->{scope} cmp $b->{scope}
        } @$rows
    ) {
        die "Duplicate $v $row->{file} directive $row->{name}\n"
          if $seen{ $row->{file} }{ $row->{scope} }{ $row->{name} }++;
        my $letter = uc substr($row->{name}, 0, 1);
        push @{ $letters{$letter} }, $row;
    }
    die "No configuration directives in $v\n" unless %letters;
    return $json->encode(\%letters);
}

sub page {
    my ($v, $key, $name, $body, $section, $toc) = @_;
    my $url = "docs/$v/" . ($key ? "$key/" : '');
    (my $id = $url) =~ s{/}{-}g;
    my $config = $key eq 'config';
    my $file = $config ? "static/search/config/$v.json" : "data/html/$id.html";
    write_file($file, $body);
    my @aliases;
    push @aliases, $url =~ s{^docs/[^/]+/}{docs/latest/}r if $v eq $latest;
    push @aliases, $url =~ s{^docs/2\.2/}{docs/2.2.0/}r if $v eq '2.2';
    my @other
      = grep { $_ ne $v && (!$key || $config || $pages{$_}{$key}) } @editions;
    my %meta = (
        body   => $file, version => $v, other => \@other,
        suffix => $key ? "$key/" : '',
        source => $key && !$config
        ? "blob/$commit{$v}/$pages{$v}{$key}"
        : "tree/$commit{$v}",
    );
    $meta{section} = $section if defined $section;
    $meta{toc} = $toc if $toc && @$toc > 1;
    my $md = "+++\ntemplate = \"manual.html\"\npath = \"$url\"\n";
    $md .= 'title = ' . $json->encode($name) . "\n";
    # Only dated announcements belong in Zola's project news feed.
    if ($key eq 'news' && (my $item = $announcements{$v})) {
        $md .= "date = $item->{date}\n";
        $md .= 'description = ' . $json->encode($item->{summary}) . "\n";
    }
    $md .= 'aliases = ' . $json->encode(\@aliases) . "\n[extra]\n";
    $md .= "$_ = " . $json->encode($meta{$_}) . "\n" for sort keys %meta;
    write_file("content/reference/$id.md", $md . "+++\n");
}

sub edition {
    my ($v) = @_;
    my (%lists, %nav_items, @search, @directives);
    for my $key (sort keys %{ $pages{$v} }) {
        my @topics;
        my $html = render($v, $key, \@topics);
        my $name = title($key);
        push @directives, directives($key, $html);
        my $section = $key =~ m{^man/.*\.([1358](?:pm|z)?)$} ? $1 : 'guide';
        $section = 'contrib' if $key =~ m{^contrib/};
        my $link = qq{<a href="$key/">$name</a>};
        $lists{$section} .= "<li>$link</li>\n";
        push @{ $nav_items{$section} }, [$name, "$key/"];

        if (@topics) {
            push @search, @topics;
        } else {
            my @terms = $html =~ /<dt id="([\w.-]+(?::[\w.:-]*)?)">/g;
            push @search, [$name, "$key/", plain($html), \@terms];
        }
        my @toc;

        while ($html =~ m{<h([23])\b[^>]* id="([^"]+)"[^>]*>(.*?)</h\1>}gs) {
            my ($level, $id, $title) = ($1, $2, plain($3));
            push @toc, [$level + 0, $id, $title];
            # NEWS is cumulative. Prefer released instructions to drafts
            # shared by both snapshot branches. List older steps first.
            if ($level == 2
                && $key eq 'news'
                && $title =~ /^Upgrading (?:from|to) /
                && ($v eq $latest || $v eq 'stable' || $v eq 'current')
                && !$included_upgrades{$title}++)
            {
                unshift @{ $upgrades{$v} }, { id => $id, title => $title };
            }
        }
        $html
          =~ s{(<dt id="([^"]+)">)(.*?)(</dt>)}{$1$3 <a class="anchor" href="#$2" aria-label="Permalink">#</a>$4}gs;
        page($v, $key, $name, $html, $section, \@toc);
    }
    my $index
      = "<h2>Guides and project files</h2><ul class=\"names\">$lists{guide}</ul>";
    for my $sec (sort keys %sections) {
        next unless $lists{$sec};
        $index
          .= qq{<h2 id="man$sec">$sections{$sec} ($sec)</h2><ul class="names">$lists{$sec}</ul>};
    }
    if ($lists{contrib}) {
        $index .= qq{<h2 id="contrib">Contributed software</h2>}
          . qq{<ul class="names">$lists{contrib}</ul>};
    }
    my @nav;
    for my $entry (
        ['8', 'Server administration (8)'],
        ['5', 'Configuration (5)'],
        ['1', 'User commands (1)'],
        ['guide', 'Guides and project files'],
        ['3', 'Library functions (3)'],
        ['3pm', 'Perl modules (3pm)'],
        ['3z', 'DBZ library (3z)'],
        ['contrib', 'Contributed software'],
    ) {
        my ($sec, $label) = @$entry;
        next unless $nav_items{$sec};
        push @nav, { id => $sec, title => $label, items => $nav_items{$sec} };
    }
    write_file("data/html/nav-$v.json", $json->encode(\@nav));
    page(
        $v, 'config', 'Configuration reference',
        configuration($v, \@directives), '5',
    );
    page($v, '', "INN $v", $index);
    write_file("static/search/$v.json", $json->encode(\@search));
    printf "%-8s %3d documents  %.12s\n", $v, scalar keys %{ $pages{$v} },
      $commit{$v};
}

inventory($_) for @editions;
for my $dir ('data/html', 'content/reference', 'static/search') {
    remove_tree($dir);
    make_path($dir);
}
make_path('static/search/config');
for my $v (keys %announcements) {
    die "No release notes for announcement $v\n" unless $pages{$v}{news};
}
support_table();
edition($_) for @editions;
die "No upgrade sections in INN $latest NEWS\n" unless $upgrades{$latest};
write_file('data/html/upgrades.json', $json->encode(\%upgrades));
close $in;
waitpid $pid, 0;
die "git cat-file failed" if $?;
