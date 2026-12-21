INN ?= ../inn
INN_REMOTE ?= origin
ZOLA ?= zola
BASE_URL ?= https://innproject.org

.PHONY: all docs build check serve
all: check

docs:
	perl scripts/docs.pl "$(INN)" "$(INN_REMOTE)"

build: docs
	$(ZOLA) build --base-url "$(BASE_URL)"

check: build
	perl scripts/check.pl "$(BASE_URL)"

serve: docs
	$(ZOLA) serve
