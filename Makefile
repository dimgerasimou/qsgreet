# SPDX-License-Identifier: GPL-3.0-or-later
# qsgreet

PREFIX  ?= /usr
DESTDIR ?=

SYSUSERS := $(DESTDIR)$(PREFIX)/lib/sysusers.d/qsgreet.conf

# Qt's shader compiler (qt6-shadertools)
QSB     ?= /usr/lib/qt6/bin/qsb

SHARE   := $(DESTDIR)$(PREFIX)/share/qsgreet
ETC     := $(DESTDIR)/etc/qsgreet
TMPFILE := $(DESTDIR)$(PREFIX)/lib/tmpfiles.d/qsgreet.conf
DOC     := $(DESTDIR)$(PREFIX)/share/doc/qsgreet
HEM     := $(DESTDIR)$(PREFIX)/share/hem/plugins
LICDIR  := $(DESTDIR)$(PREFIX)/share/licenses/qsgreet

BASHCOMP := $(DESTDIR)$(PREFIX)/share/bash-completion/completions/qsgreet
ZSHCOMP  := $(DESTDIR)$(PREFIX)/share/zsh/site-functions/_qsgreet
FISHCOMP := $(DESTDIR)$(PREFIX)/share/fish/vendor_completions.d/qsgreet.fish

SHADERS := $(patsubst %.frag,%.frag.qsb,$(wildcard src/shaders/*.frag))

.PHONY: all install uninstall preview demo examples clean
.DEFAULT_GOAL := all

all: $(SHADERS)

%.frag.qsb: %.frag
	@command -v $(QSB) >/dev/null || { \
		echo "qsb not found: install qt6-shadertools or set QSB=/path/to/qsb" >&2; \
		exit 1; }
	@echo "  QSB      $@"
	@$(QSB) --qt6 -o $@ $<

install: all
	@echo "  INSTALL  $(SHARE)"
	@rm -rf $(SHARE)
	@install -Dm644 -t $(SHARE) src/*.qml src/*.js
	@install -Dm644 -t $(SHARE)/config src/config/*
	@install -Dm644 -t $(SHARE)/schema src/schema/*
	@install -Dm644 -t $(SHARE)/examples config/greeter.toml config/lock.toml config/theme.toml
	@install -Dm644 -t $(SHARE)/shaders $(SHADERS)
	@install -Dm755 -t $(SHARE)/scripts src/scripts/*
	@install -Dm755 -t $(DESTDIR)$(PREFIX)/bin bin/qsgreet
	@# the pages in the settings of hem, if it is there
	@for p in greeter lock; do \
		install -Dm644 -t $(HEM)/$$p plugins/$$p/Plugin.qml; \
		install -Dm644 src/schema/$$p.json $(HEM)/$$p/options.json; \
	done
	@install -Dm644 config/sysusers.conf $(SYSUSERS)
	@[ -n "$(DESTDIR)" ] || systemd-sysusers $(SYSUSERS)
	@install -Dm644 config/tmpfiles.conf $(TMPFILE)
	@install -Dm644 -t $(DOC) README.md config/greetd.toml config/hyprland.lua
	@install -Dm644 completions/qsgreet.bash $(BASHCOMP)
	@install -Dm644 completions/_qsgreet $(ZSHCOMP)
	@install -Dm644 completions/qsgreet.fish $(FISHCOMP)
	@install -Dm644 LICENSE $(LICDIR)/LICENSE
	@# Don't overwrite /etc files on update.
	@for f in greeter.toml hyprland.lua; do \
		if [ -n "$(DESTDIR)" ] || [ ! -e $(ETC)/$$f ]; then \
			echo "  INSTALL  $(ETC)/$$f"; \
			install -Dm644 config/$$f $(ETC)/$$f; \
		else \
			echo "  KEEP     $(ETC)/$$f"; \
		fi; \
	done
	@[ -n "$(DESTDIR)" ] || systemd-tmpfiles --create $(TMPFILE)

uninstall:
	@echo "  REMOVE   $(SHARE)"
	@rm -rf $(SHARE) $(DESTDIR)$(PREFIX)/bin/qsgreet $(TMPFILE) $(DOC) $(LICDIR) $(SYSUSERS) $(HEM)/greeter $(HEM)/lock \
		$(BASHCOMP) $(ZSHCOMP) $(FISHCOMP)

# Look at the login screen, or with SCREEN=lock at the lock screen, inside your
# own session. Esc on an empty password field closes it.
SCREEN ?= greeter

preview: all
	@QSGREET_SHARE=$(CURDIR)/src bin/qsgreet preview $(SCREEN)

# the same with made-up users, sessions and hostname
demo: all
	@QSGREET_DEMO=1 QSGREET_SHARE=$(CURDIR)/src bin/qsgreet preview $(SCREEN)

# Make config/*.toml again after changing src/schema (needs jq).
examples:
	@tools/examples

clean:
	@rm -f $(SHADERS)
