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

1. **Accept a feed.** [incoming.conf(5)](../docs/latest/man/incoming.conf.5/)
   identifies the peers that may send articles to innd.
2. **Store the article.** [storage.conf(5)](../docs/latest/man/storage.conf.5/)
   selects the storage method. [expire.ctl(5)](../docs/latest/man/expire.ctl.5/)
   sets retention policies.
3. **Forward it.** [newsfeeds(5)](../docs/latest/man/newsfeeds.5/)
   selects articles for each destination. For streaming feeds,
   [innfeed.conf(5)](../docs/latest/man/innfeed.conf.5/) describes the
   connections to the receiving servers. Julien Élie shows
   [how to set up an NNTP peer with innfeed](https://www.youtube.com/watch?v=71ENBZTL0YY)
   in a video on YouTube.
4. **Serve readers.** [readers.conf(5)](../docs/latest/man/readers.conf.5/)
   controls who can read and post through nnrpd.

## Check the server

    inncheck
    ctlinnd mode

[inncheck(8)](../docs/latest/man/inncheck.8/) reports configuration and
permission problems. On a running server, [ctlinnd(8)](../docs/latest/man/ctlinnd.8/)
can report the current operating mode. If a change does not take effect,
check the relevant manual for reload or restart instructions.

For more help, see the [FAQ](../docs/latest/faq/) or ask in
[news.software.nntp](../community/).
