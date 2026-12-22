+++
title = "Related projects"
+++

## Newsgroups and hierarchies

Browse the [Usenet Hierarchy Directory](https://usenet.blueworldhosting.com/hierarchies/)
to look up newsgroups and see which hierarchies are managed. Julien Élie
created the original directory. The
[Usenet Hierarchies project](https://github.com/InterNetNews/usenet-hierarchies)
maintains the site and its data.

Julien based the
[hierarchy database](https://github.com/InterNetNews/usenet-hierarchies/tree/main/nas)
on fields from the experimental Netnews Administration System (NAS)
protocol defined in [RFC 4707](https://www.rfc-editor.org/rfc/rfc4707).
Some fields, including links to hierarchy charters and rules, rely on
manual updates and may be incomplete.

* Julien Élie’s [usenet-signcontrol](https://github.com/Julien-Elie/usenet-signcontrol)
  lets hierarchy administrators prepare and sign `newgroup`, `rmgroup` and
  `checkgroups` control articles.
* Russ Allbery’s [control-archive](https://github.com/rra/control-archive)
  archives control articles, exports newsgroup lists and generates
  [control.ctl(5)](../docs/latest/man/control.ctl.5/) files for INN.

See [hierarchy administration](../usenet/#hierarchy-administration) for how
these articles affect the groups on a news server.

## Filtering

[innd(8)](../docs/latest/man/innd.8/) can filter articles that arrive from
peers. [nnrpd(8)](../docs/latest/man/nnrpd.8/) can filter articles that
local readers post.

* [cleanfeed-ng](https://github.com/infybofh/cleanfeed-ng) filters spam
  and excessive multiposting on incoming feeds using INN’s Perl interface.
  It continues development of [Cleanfeed](https://github.com/crooks/cleanfeed),
  the original Perl filter.
* [PyClean](https://github.com/crooks/PyClean) is a Python filter based
  on Cleanfeed. It examines articles arriving at innd.
* [Postfilter-NG](https://github.com/infybofh/postfilter-ng) checks articles
  submitted to nnrpd. Its audit mode lets administrators see which posts
  a rule would reject before enabling it.

See the [Perl hooks](../docs/latest/hook-perl/) and
[Python hooks](../docs/latest/hook-python/) for the interfaces and examples.

## Peering and feeds {#feeds}

* [GUP](https://github.com/rfc1036/gup) lets peers request changes to
  their subscriptions. See [newsfeeds(5)](../docs/latest/man/newsfeeds.5/)
  for the subscription patterns INN uses to select articles.
* [innduct](https://www.chiark.greenend.org.uk/ucgi/~ian/git-manpage/innduct.git/innduct.8)
  streams articles to a peer as an alternative to
  [innfeed(8)](../docs/latest/man/innfeed.8/).
* [suck](https://github.com/lazarus-pkgs/suck) retrieves articles over
  an NNTP reader connection and sends local posts upstream. It can serve
  a small site without a dedicated news feed.

## Web interfaces

[NewsPortal](https://gitlab.com/yamo-nntp/newsportal) is a PHP web client
that lets people read and post articles through an NNTP server such as INN.

---

Third-party tools are maintained independently. Please send questions and
bug reports to the maintainers of the relevant project.
