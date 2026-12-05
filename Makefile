PREFIX ?= $(HOME)/.local
MODULE_DESTINATION ?= $(PREFIX)/share/modulefiles

completions=$(wildcard share/bash-completion/completions/*.bash)
generated_completions=$(subst src/,share/bash-completion/completions/,$(wildcard src/*))

moduledir=share/modulefiles
modulefile=$(moduledir)/completion-supplement

ifeq ($(shell uname),Darwin)
	INSTALL=ginstall
else
	INSTALL=install
endif

all: install-deps
install-deps: $(modulefile) $(generated_completions)

share/bash-completion/completions/%: src/%/parser.py src/%/value-functions.bash
	GENERATE_COMPLETION=1 $< >$@
	cat src/$*/value-functions.bash >>$@

install: install-deps
	for comp in $(completions) ; do install -vD -m 644 $${comp} $(DESTDIR)$(PREFIX)/$${comp} ; done
	install -D -m 644 $(modulefile) $(DESTDIR)$(MODULE_DESTINATION)/completion-supplement-cmc

$(modulefile):$(modulefile).in
	sed 's|@PREFIX@|$(PREFIX)|g' $^ >$@

install-dev: install-deps
	mkdir -p $(DESTDIR)$(PREFIX)/share/bash-completion/completions $(DESTDIR)$(MODULE_DESTINATION)
	for comp in $(completions) ; do ln -snfv $(PWD)/$${comp} $(DESTDIR)$(PREFIX)/$${comp} ; done
	ln -snf $(PWD)/$(modulefile) $(DESTDIR)$(MODULE_DESTINATION)/completion-supplement-cmc

clean:
	@for f in $(generated_completions) ; do rm -fv $$f ; done
	@rm -fv $(modulefile)
