+++
title = "Upgrading INN"
template = "upgrade.html"

[extra.topics]
"Upgrading-from-2.2-to-2.3" = "Rebuilding history and overview databases and configuring article storage."
"Upgrading-from-2.3-to-2.4" = "Quoting values in inn.conf and converting existing configuration files."
"Upgrading-from-2.4-to-2.5" = "Processing control articles and replacing overview.fmt settings."
"Upgrading-from-2.5-to-2.6" = "Changes to pullnews, mailpost and build options."
"Upgrading-from-2.6-to-2.7" = "Changes to readers.conf, innreport and the handling of shared secrets."
+++

Run `innconfval version` on the existing server to identify your starting
release. Choose the target series in the [support table](../docs/#support).

Read the release notes for every version between yours and the target,
including maintenance releases. If you are crossing several series, read
each upgrade section in order. For example, to move from 2.5 to 2.7,
read the 2.5 to 2.6 instructions and then the 2.6 to 2.7 instructions.
