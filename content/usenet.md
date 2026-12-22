+++
title = "Usenet and standards"
+++

Usenet is a distributed discussion system. Each server keeps a local
collection of articles organized into newsgroups. Administrators decide
which groups to carry and arrange to exchange articles with peers.

When a reader posts an article, the local server can offer it to its
peers. They in turn offer it to theirs. An article may arrive by many
routes. Its Message-ID lets a server recognize a copy it has already seen.

## Hierarchy administration

A hierarchy is a family of newsgroups with a common prefix. For example,
`news.software.nntp` belongs to the `news.*` hierarchy. The
[Usenet Hierarchy Directory](https://usenet.blueworldhosting.com/hierarchies/)
lists groups and identifies managed hierarchies.

In a managed hierarchy, administrators publish a list of groups and send
control articles to announce changes.

* `newgroup` requests creation of a group or a change to its moderation status.
* `rmgroup` requests removal of a group.
* `checkgroups` supplies a list of groups and descriptions that a server
  can compare with its own list.

Each news administrator decides which requests to honor. On an INN server,
[controlchan(8)](../docs/latest/man/controlchan.8/) applies the rules in
[control.ctl(5)](../docs/latest/man/control.ctl.5/). A rule can require
[pgpverify(1)](../docs/latest/man/pgpverify.1/) to verify the sender’s
signature. Put site-specific rules in `control.ctl.local`.

To see which groups your server carries, check [active(5)](../docs/latest/man/active.5/).
The [newsgroups(5)](../docs/latest/man/newsgroups.5/) file gives their
one-line descriptions.

[RFC 4707](https://www.rfc-editor.org/rfc/rfc4707) describes the experimental
Netnews Administration System (NAS). Julien Élie’s
[hierarchy database](https://github.com/InterNetNews/usenet-hierarchies/tree/main/nas)
uses the field names defined in that protocol. For example, `Rules` points
to a hierarchy’s procedures for creating, renaming or removing newsgroups.

For more on running a hierarchy, see Russ Allbery’s
[Usenet Hierarchy Administration FAQ](https://www.eyrie.org/~eagle/faqs/usenet-hier.html)
and his notes on [Big Eight hierarchy maintenance](https://www.eyrie.org/~eagle/big-8/).
Julien Élie’s guides in French cover
[group lists](https://www.trigofacile.com/divers/usenet/hierarchies.htm),
[control articles](https://www.trigofacile.com/divers/usenet/articles-controle.htm)
and [signing control articles](https://www.trigofacile.com/divers/usenet/clefs/signcontrol.htm).
See also the [tools for hierarchy administrators](../projects/#newsgroups-and-hierarchies).

## Protocols

The Network News Transfer Protocol (NNTP) carries articles between servers
and connects newsreaders to servers.

* [RFC 3977](https://www.rfc-editor.org/rfc/rfc3977) defines NNTP.
* [RFC 4642](https://www.rfc-editor.org/rfc/rfc4642) defines the `STARTTLS`
  extension. [RFC 8143](https://www.rfc-editor.org/rfc/rfc8143) updates
  its recommendations for using TLS with NNTP.
* [RFC 4643](https://www.rfc-editor.org/rfc/rfc4643) covers authentication.
* [RFC 4644](https://www.rfc-editor.org/rfc/rfc4644) describes streaming feeds.
* [RFC 6048](https://www.rfc-editor.org/rfc/rfc6048) extends the `LIST` command.
* [RFC 8054](https://www.rfc-editor.org/rfc/rfc8054) defines the `COMPRESS` extension.

The Netnews standards describe the articles themselves and how servers
handle them.

* [RFC 5536](https://www.rfc-editor.org/rfc/rfc5536) defines the article format.
* [RFC 5537](https://www.rfc-editor.org/rfc/rfc5537) describes how articles
  move through the network.
* [RFC 5538](https://www.rfc-editor.org/rfc/rfc5538) defines the `news:`
  and `nntp:` URI schemes for referring to newsgroups and articles.
* [RFC 8315](https://www.rfc-editor.org/rfc/rfc8315) defines the
  `Cancel-Lock` and `Cancel-Key` header fields.

Russ Allbery’s archives trace the development of the
[NNTP](https://www.eyrie.org/~eagle/nntp/) and
[Usenet article format and protocol](https://www.eyrie.org/~eagle/usefor/)
standards. See the [administrator’s guide](../guides/) to follow an article
through INN.
