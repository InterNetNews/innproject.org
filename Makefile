INN ?= ../inn
INN_REMOTE ?= origin
ZOLA ?= zola
BASE_URL ?= https://innproject.org

.PHONY: all docs build check serve diagram
all: check

docs:
	perl scripts/docs.pl "$(INN)" "$(INN_REMOTE)"

build: docs
	$(ZOLA) build --base-url "$(BASE_URL)"

check: build
	perl scripts/check.pl "$(BASE_URL)"

serve: docs
	$(ZOLA) serve

# Only needed after editing the diagram. Normal builds use the saved SVG.
diagram:
	perl scripts/diagram.pl
