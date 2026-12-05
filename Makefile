completions=$(wildcard share/bash-completion/completions/*.bash)
PREFIX ?= $(HOME)/.local
MODULE_DESTINATION ?= $(PREFIX)/share/modulefiles

moduledir=share/modulefiles
modulefile=$(moduledir)/completion-supplement

ifeq ($(shell uname),Darwin)
	INSTALL=ginstall
else
	INSTALL=install
endif

all: $(modulefile)

install:$(modulefile)
	for comp in $(completions) ; do install -vD -m 644 $${comp} $(DESTDIR)$(PREFIX)/$${comp} ; done
	install -D -m 644 $(modulefile) $(DESTDIR)$(MODULE_DESTINATION)/completion-supplement-cmc

$(modulefile):$(modulefile).in
	sed 's|@PREFIX@|$(PREFIX)|g' $^ >$@

install-dev:$(modulefile)
	mkdir -p $(DESTDIR)$(PREFIX)/share/bash-completion/completions $(DESTDIR)$(MODULE_DESTINATION)
	for comp in $(completions) ; do ln -snfv $(PWD)/$${comp} $(DESTDIR)$(PREFIX)/$${comp} ; done
	ln -snf $(PWD)/$(modulefile) $(DESTDIR)$(MODULE_DESTINATION)/completion-supplement-cmc
