# InterNetNews website

The source of [innproject.org](https://innproject.org/). The initial
[GitHub Pages address](https://internetnews.github.io/innproject.org/)
works before the domain is connected.

Zola renders the site. Perl reads the manuals directly from Git objects in
[InterNetNews/inn](https://github.com/InterNetNews/inn). It uses
Pod::Simple::XHTML for POD and mandoc for older roff manuals. It also
reads POD embedded in scripts and Perl modules. No INN build is required.

## Local preview

Install Git, make, Zola 0.23.6, Perl with Pod::Simple, HTML::Parser and URI,
and mandoc. FreeBSD includes mandoc in the base system. The FreeBSD ports
for the other tools include www/zola, www/p5-HTML-Parser and
net/p5-URI. On Ubuntu, see the Pages workflow for the packages and Zola
release.

Use a full clone of INN next to this checkout, including release tags and
the remote branches named in data/versions.json.

    git clone https://github.com/InterNetNews/inn.git ../inn
    make check
    make serve

For an existing checkout, fetch recent revisions first. If the upstream
remote is called gh, for example, run

    git -C ../inn fetch gh --tags
    make check INN=../inn INN_REMOTE=gh
    make serve INN=../inn INN_REMOTE=gh

Open the local URL printed by Zola. After generating the manuals once,
run zola serve directly when editing templates, CSS or Markdown.
Use make check BASE_URL=https://internetnews.github.io/innproject.org
to test the project subdirectory. Both BSD make and GNU make work.

## Maintenance

* Edit the project pages under content/ and the shared layout under
  templates/. The download page loads its packaging status badge from
  Repology. All other assets are local. The manuals and alphabetical
  configuration indexes work without JavaScript. Enabling it adds
  full-text search, filtering and version comparisons, and keeps the
  selected section when switching between editions. Search accepts
  `man 5 inn.conf`, `inn.conf(5)` and `inn.conf` for direct lookup.
* Edit manuals in the INN repository. The renderer reads release tags and
  remote-tracking branches, independently of the checked-out branch.
  Corrections to the conversion of historical documents belong in
  scripts/docs.pl.
* For a new release, prepend the tag to data/versions.json and add a
  short announcement to data/news.json. Check the source tarball and
  signature at ISC. Update the stable branch when a new series opens.
  The renderer dates the matching release notes for the Atom feed at
  /atom.xml. Run make check after changing the announcement data.
* The support table follows SECURITY.md on the development branch.
  The upgrade guide links to headings in NEWS from the latest release,
  STABLE and CURRENT, in that order of preference. Add a short topic
  description to content/upgrade.md for a new release series.
* The configuration index at /docs/VERSION/config/ comes from definition
  lists in section 5 of that edition's manuals. The comparison at /compare/
  reads the same indexes from static/search/config/. It compares names
  and scopes, so a documentation change alone can affect the results.
  Record confirmed renames and moves in data/renames.json with the
  relevant heading ID from the latest release notes. Omit the names
  mapping when only the file changed names.
* Each tag has permanent URLs under /docs/VERSION/. The first release
  supplies /docs/latest/. Tags 2.2 and 2.2.0 share a tree. The latter
  redirects to 2.2. The two moving editions are /docs/stable/ and
  /docs/current/.
* The renderer replaces content/reference/, data/html/ and static/search/
  on every run. Zola writes public/. Keep these generated files out of Git.

## Article diagram

Edit static/inn.pic and run `make diagram` with dpic installed. Commit
the drawing and templates/article.svg.html together. Only this target
needs dpic. The comments beside the shapes give the manual paths for
the latest edition. The two filter hooks have separate links in
scripts/diagram.pl.

To typeset the same drawing with GNU pic, run

    groff -p -Tpdf static/inn.pic > inn.pdf

## External links

`make check` collects HTTP and HTTPS destinations in
public/external-links.json without contacting them. It keeps one
referring page per URL, preferring the project pages, then CURRENT
and STABLE, then archived manuals. The per-manual GitHub source links
are omitted. To check the destinations locally, run

    perl scripts/external.pl

The separate External links workflow checks the published list on Mondays
at 09:23 UTC and on manual runs. It uses curl to follow redirects and
retry transient errors. Review the job summary for URLs and referring
pages. Project link failures fail only this workflow. The report flags
authentication, access and rate limits for manual review. Links in
generated manuals are advisory. Fix those in the INN sources where
appropriate.

## Publishing

Select GitHub Actions as the Pages source. Pull requests build and check
the site. Pushes to main and manual runs on main also deploy. The daily
run skips deployment when the three source revisions are unchanged.

For the domain cutover, verify innproject.org under the organization's
Pages settings, then set the repository's Pages custom domain. Configure
the apex and www records following the
[GitHub Pages instructions](https://docs.github.com/en/pages/configuring-a-custom-domain-for-your-github-pages-site/managing-a-custom-domain-for-your-github-pages-site).
Run the Website workflow on main to rebuild with the new base URL. Enable
HTTPS enforcement once the certificate is ready.
