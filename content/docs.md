+++
title = "Documentation"
template = "docs.html"
+++

## Contributed software

INN ships these utilities in the `contrib` directory. They may need
local changes before use.

* [thdexpire](latest/contrib/thdexpire/) expires articles when a timehash
  or timecaf spool runs low on space or inodes.
* [tunefeed](latest/contrib/tunefeed/) compares two servers’ `active` files
  to build a newsgroup pattern for an outgoing feed.

## Further reading

* [Installer et configurer un serveur de nouvelles INN2](https://pasdenom.info/usenet/installer_un_serveur_de_news_INN.html)
  is a French guide to installing and configuring INN.
* [Konzepte und Funktionsweise des INN](https://th-h.de/net/usenet/servers/inn/overview/)
  is a German overview of how the parts of an INN server work together.
* The [inn-workers archives](https://lists.isc.org/pipermail/inn-workers/)
  cover design decisions, bug reports and patches.
