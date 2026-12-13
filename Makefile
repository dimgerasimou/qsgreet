PREFIX  ?= /usr
DESTDIR ?=

SHARE   = $(DESTDIR)$(PREFIX)/share/qsgreet
ETC     = $(DESTDIR)/etc/qsgreet
TMPFILE = $(DESTDIR)$(PREFIX)/lib/tmpfiles.d/qsgreet.conf
DOC     = $(DESTDIR)$(PREFIX)/share/doc/qsgreet
LICDIR  = $(DESTDIR)$(PREFIX)/share/licenses/qsgreet

# Qt's shader compiler (qt6-shadertools)
QSB     ?= /usr/lib/qt6/bin/qsb
SHADERS  = $(patsubst %.frag,%.frag.qsb,$(wildcard src/shaders/*.frag))

.PHONY: all install uninstall preview clean

all: $(SHADERS)

%.frag.qsb: %.frag
	$(QSB) --qt6 -o $@ $<

install: all
	install -Dm644 -t $(SHARE) src/*.qml
	install -Dm644 -t $(SHARE)/shaders $(SHADERS)
	install -Dm755 -t $(SHARE)/scripts src/scripts/*
	install -Dm644 config/tmpfiles.conf $(TMPFILE)
	install -Dm644 -t $(DOC) README.md config/greetd.toml config/config.json config/hyprland.lua
	install -Dm644 LICENSE $(LICDIR)/LICENSE
	# /etc files: a package always ships them (pacman keeps edits via
	# backup=); a plain `make install` never overwrites existing ones.
	for f in config.json hyprland.lua; do \
		if [ -n "$(DESTDIR)" ] || [ ! -e $(ETC)/$$f ]; then \
			install -Dm644 config/$$f $(ETC)/$$f; \
		fi; \
	done
	[ -n "$(DESTDIR)" ] || systemd-tmpfiles --create $(TMPFILE)

uninstall:
	rm -rf $(SHARE) $(TMPFILE) $(DOC) $(LICDIR)
	@echo "Left /etc/qsgreet and /var/cache/qsgreet in place."

# Run it inside your own Hyprland session with the repo's config. Without
# greetd, logging in is disabled; Esc on an empty password field quits.
preview: all
	QSGREET_CONFIG=$(CURDIR)/config/config.json quickshell -p src

clean:
	rm -f $(SHADERS)
