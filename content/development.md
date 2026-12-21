+++
title = "Development"
+++

INN development takes place on [GitHub](https://github.com/InterNetNews/inn).
The main branch tracks the next major release. The stable branch receives
maintenance updates. The [documentation index](../docs/) links to both.

## Working from Git

    git clone https://github.com/InterNetNews/inn.git
    cd inn
    ./autogen
    ./configure
    make bootstrap
    make test

Read [BOOTSTRAP](https://github.com/InterNetNews/inn/blob/main/BOOTSTRAP)
for prerequisites. The [developer guide](../docs/current/hacking/) covers
coding style, portability, and testing.

## Contributing

Search [existing issues](https://github.com/InterNetNews/inn/issues) before
opening a bug report. Include the INN version, platform, build options,
and a way to reproduce the problem. For a suspected vulnerability,
[contact the maintainers privately](../security/).

Submit changes against the main branch as a
[pull request](https://github.com/InterNetNews/inn/pulls) or send a patch
in the body of a message to [inn-workers](../community/).

The [website source](https://github.com/InterNetNews/innproject.org) is
maintained separately. Corrections to the manuals belong in the INN repository.
