+++
title = "Administrator’s guide"
+++

## Find the active configuration

On an existing installation, run these commands as the news administrator
with INN’s binary directory on your path.

    innconfval version
    innconfval pathetc
    innconfval -C

The first two commands print the installed version and the configuration
directory. The third checks [inn.conf(5)](../docs/latest/man/inn.conf.5/).
Use the version number to choose the corresponding [manuals](../docs/).

For a new installation, start with the [checklist](../docs/latest/checklist/).
Package installations can skip the compilation steps. For an existing
server, follow the [upgrade guide](../upgrade/).

## Follow an article through the server

{% set versions = load_data(path="data/versions.json") %}
{% set edition = "../docs/" ~ versions.releases[0] ~ "/" %}

This example follows an article through a server that both feeds other
sites and serves readers. A transit server can omit the reader service
and [overview database]({{ edition }}man/inn.conf.5/#enableoverview).

{% include "article-path.html" %}

1. **Check the offer.** [incoming.conf(5)]({{ edition }}man/incoming.conf.5/)
   identifies the peers that may send articles. [innd(8)]({{ edition }}man/innd.8/)
   checks the Message-ID against [history(5)]({{ edition }}man/history.5/)
   to recognize duplicates. Optional [Perl]({{ edition }}hook-perl/#The-innd-Perl-Filter)
   and [Python]({{ edition }}hook-python/#Writing-an-innd-Filter) hooks
   can reject unwanted articles.
2. **File the article.** [storage.conf(5)]({{ edition }}man/storage.conf.5/)
   selects the storage method. The storage manager returns a token that
   identifies the stored article. INN records the token in history and
   builds overview entries for the newsgroups that carry the article.
   [expire.ctl(5)]({{ edition }}man/expire.ctl.5/) sets retention policies.
3. **Forward it.** [newsfeeds(5)]({{ edition }}man/newsfeeds.5/) selects
   the destinations. In a typical channel feed, innd sends the storage
   token, Message-ID and peer names to [innfeed(8)]({{ edition }}man/innfeed.8/).
   The feeder retrieves the article from the spool and sends it to the peers
   configured in [innfeed.conf(5)]({{ edition }}man/innfeed.conf.5/).
4. **Serve readers.** [nnrpd(8)]({{ edition }}man/nnrpd.8/) uses
   [readers.conf(5)]({{ edition }}man/readers.conf.5/) to control access.
   It can list subjects and authors from overview and retrieve a selected
   article from the spool.

Julien Élie demonstrates [how to set up an NNTP peer with innfeed](https://www.youtube.com/watch?v=71ENBZTL0YY).

## Check the server

    inncheck
    ctlinnd mode

[inncheck(8)](../docs/latest/man/inncheck.8/) reports configuration and
permission problems. On a running server, [ctlinnd(8)](../docs/latest/man/ctlinnd.8/)
can report the current operating mode. If a change does not take effect,
check the relevant manual for reload or restart instructions.

For more help, see the [FAQ](../docs/latest/faq/) or ask in
[news.software.nntp](../community/).
