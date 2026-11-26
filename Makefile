# Makefile for the proper-sites guide. Licence: MIT (see LICENSE).
#
#   make test               run the self-test against the fixture sites
#   make verify URL=https://example.org [ARGS=--no-third-party]

.POSIX:

URL =
ARGS =

test:
	sh tools/test.sh

verify:
	@if [ -z "$(URL)" ]; then echo "usage: make verify URL=https://example.org [ARGS=--no-third-party]"; exit 2; fi
	sh tools/verify.sh $(ARGS) "$(URL)"

.PHONY: test verify
