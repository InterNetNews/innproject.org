+++
title = "Usenet and standards"
+++

Usenet is a distributed discussion system. Each server keeps a local
collection of articles organized into newsgroups. Administrators decide
which groups to carry and arrange to exchange articles with peers.

When a reader posts an article, the local server can offer it to its
peers. They in turn offer it to theirs. An article may arrive by many
routes. Its Message-ID lets a server recognize a copy it has already seen.

## Protocols

The Network News Transfer Protocol (NNTP) carries articles between servers
and connects newsreaders to servers.

* [RFC 3977](https://www.rfc-editor.org/rfc/rfc3977) defines NNTP.
* [RFC 4643](https://www.rfc-editor.org/rfc/rfc4643) covers authentication.
* [RFC 4644](https://www.rfc-editor.org/rfc/rfc4644) describes streaming feeds.
* [RFC 5536](https://www.rfc-editor.org/rfc/rfc5536) defines article format.
* [RFC 5537](https://www.rfc-editor.org/rfc/rfc5537) describes how articles
  move through the network.
* [RFC 8143](https://www.rfc-editor.org/rfc/rfc8143) covers TLS with NNTP.

See the [administrator’s guide](../guides/) for how INN implements these roles.
