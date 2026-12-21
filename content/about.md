+++
title = "About InterNetNews"
+++

## Maintainers

[Kevin Bowling](https://csiph.com/) and
[Jesse Rehmer](https://usenet.blueworldhosting.com/) maintain INN.
The [Internet Systems Consortium](https://www.isc.org/) supports the
project and hosts its mailing lists.

See [Community](../community/) for help running a news server and
[Development](../development/) to report a bug or contribute a patch.

## Project history

Rich Salz wrote INN in 1991 as a faster alternative to C News.
INN brought the work of receiving, storing, and forwarding Usenet articles
together in a long-running server process, [innd(8)](../docs/latest/man/innd.8/).
A separate program, [nnrpd(8)](../docs/latest/man/nnrpd.8/), handles
connections from newsreaders.

Dave Barr made four unofficial releases before ISC took over maintenance.
James Brister, the original author of [innfeed(8)](../docs/latest/man/innfeed.8/),
led the project through INN 2.2. Katsuhiro Kondou then shared maintenance
with Russ Allbery and brought the different overview methods together
under a common interface.

Russ Allbery led development of INN 2.3 and 2.4 from 2000 to 2007 and
continued to guide the design of INN for many years. He wrote the test
framework and the [INN 2.x FAQ](../docs/latest/faq/) and improved the
build system and documentation.

Julien Élie was the lead maintainer from 2008 to 2026, spanning INN 2.5
through 2.7. He brought innd and nnrpd into line with RFC 3977, added
NNTP compression and Cancel-Lock support, and converted much of the
documentation to POD.

As Russ and Julien retire, we thank them for decades of work on INN and
for helping generations of news administrators run their servers. The
[contributors list](../docs/current/contributors/) records the work of
many others who have shaped INN.

## Project resources

* [Copyright and license terms](../docs/latest/license/)
* [INN history](https://github.com/InterNetNews/inn/blob/main/doc/history)
* [Russ Allbery’s INN resources](https://www.eyrie.org/~eagle/software/inn/)
* [Usenet protocols and standards](../usenet/)
* [Related projects](../projects/)
* [How to contribute](../development/)
