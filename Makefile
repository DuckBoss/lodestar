# lodestar release tarball builder.
#
#   make dist    — build dist/lodestar-<version>.tar.gz plus its
#                  .sha256sum sidecar (the release artifacts)
#   make clean   — remove dist/
#
# The tarball layout is a contract: install.sh extracts it expecting a
# top-level lodestar/ directory, and downloads the .sha256sum sidecar to
# verify the tarball before extracting. scripts/selftest.sh validates both
# by installing a locally built tarball, so a broken layout or checksum
# fails the selftest before it fails users.

# Release version: first line of the VERSION file. Validated to look like
# X.Y.Z before any recipe runs — VERSION is substituted textually into
# recipe lines, so a stray metacharacter must never reach a shell. The
# guard reads the file directly (never interpolates $(VERSION)) for that
# reason.
VERSION := $(shell head -n1 VERSION)
ifneq (1,$(shell head -n1 VERSION | grep -cE '^[0-9]+\.[0-9]+\.[0-9]+$$'))
$(error VERSION file must look like X.Y.Z on its first line (e.g. 0.1.0))
endif

DIST    := dist
STAGE   := $(DIST)/lodestar
TARBALL := $(DIST)/lodestar-$(VERSION).tar.gz

# Everything that ships in the release tarball. install.sh itself is
# fetched from the repository (raw/main), not packaged in the tarball.
PAYLOAD := scripts templates docs skills adapters \
           AGENTS.md VERSION LICENSE README.md

.PHONY: dist clean

dist:
	rm -rf $(STAGE) $(TARBALL)
	mkdir -p $(STAGE)
	cp -R $(PAYLOAD) $(STAGE)/
	rm -rf $(STAGE)/scripts/helpers/__pycache__
	tar -C $(DIST) -czf $(TARBALL) lodestar
	# bare filename inside so sha256sum -c works wherever both files sit
	cd $(DIST) && sha256sum lodestar-$(VERSION).tar.gz > lodestar-$(VERSION).tar.gz.sha256sum
	@echo "built $(TARBALL)"
	@echo "      $(TARBALL).sha256sum"

clean:
	rm -rf $(DIST)
