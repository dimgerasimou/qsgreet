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
LICDIR  := $(DESTDIR)$(PREFIX)/share/licenses/qsgreet

SHADERS := $(patsubst %.frag,%.frag.qsb,$(wildcard src/shaders/*.frag))

.PHONY: all install uninstall preview demo clean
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
	@install -Dm644 -t $(SHARE) src/*.qml
	@install -Dm644 -t $(SHARE)/shaders $(SHADERS)
	@install -Dm755 -t $(SHARE)/scripts src/scripts/*
	@install -Dm755 -t $(DESTDIR)$(PREFIX)/bin bin/qsgreet
	@install -Dm644 config/sysusers.conf $(SYSUSERS)
	@[ -n "$(DESTDIR)" ] || systemd-sysusers $(SYSUSERS)
	@install -Dm644 config/tmpfiles.conf $(TMPFILE)
	@install -Dm644 -t $(DOC) README.md config/greetd.toml config/config.json config/hyprland.lua
	@install -Dm644 LICENSE $(LICDIR)/LICENSE
	@# Don't overwrite /etc files on update.
	@for f in config.json hyprland.lua; do \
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
	@rm -rf $(SHARE) $(DESTDIR)$(PREFIX)/bin/qsgreet $(TMPFILE) $(DOC) $(LICDIR) $(SYSUSERS)

# Run it inside your own Hyprland session with the repo's config. Without
# greetd, logging in is disabled; Esc on an empty password field quits.
preview: all
	@QSGREET_CONFIG=$(CURDIR)/config/config.json quickshell -p src

demo: all
	@QSGREET_DEMO=1 QSGREET_CONFIG=$(CURDIR)/config/config.json quickshell -p src

clean:
	@rm -f $(SHADERS)
