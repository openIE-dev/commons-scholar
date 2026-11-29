PREFIX ?= /usr/local
BINDIR ?= $(PREFIX)/bin

.PHONY: install check

check:
	sh -n scholar.sh

install:
	install -d "$(DESTDIR)$(BINDIR)"
	install -m 0755 scholar.sh "$(DESTDIR)$(BINDIR)/commons-scholar"
