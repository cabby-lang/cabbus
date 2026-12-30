# CabBus: a music studio in Cabby (tracks, a mixer, a piano roll).
#
#   make            cabbus, compiled
#   make check      type- and ownership-check it, and its style
#   make test       its tests (tests/run.sh): its window run by a script
#                   with no screen, recording from a file
#   make install    into $(PREFIX)/bin, with a .desktop file
#   make uninstall  takes them out again
#   make apk        cabbus.apk, an Android app (Cabby's android/README.md
#                   says what that needs)
#
# Needs Cabby with fingers (on_pan, #178), and its gui and sound libraries.

CABBY   ?= cabby
PREFIX  ?= /usr/local
SOURCES := $(wildcard src/*.cby)

all: cabbus

cabbus: $(SOURCES)
	$(CABBY) -c src/cabbus.cby -o $@

apk: $(SOURCES)
	$(CABBY) -c src/cabbus.cby --android --app-name CabBus --app-id org.cabby.cabbus -o cabbus.apk

check:
	$(CABBY) --check src/cabbus.cby
	$(CABBY) --style src/cabbus.cby src/project.cby src/clicks.cby

test: cabbus
	tests/run.sh ./cabbus

# CabBus as a Mac app (CabBus.app: its icon in Launchpad, the Dock and
# Spotlight), made by Cabby's cabby-mac-app; make install on a Mac puts it
# in /Applications (APPLICATIONS=~/Applications: your own alone)
APPLICATIONS ?= /Applications
# (beside the cabby it's built with, if that's Cabby's own folder; else installed)
CABBY_MAC_APP ?= $(if $(wildcard $(dir $(CABBY))tools/cabby-mac-app),$(dir $(CABBY))tools/cabby-mac-app,cabby-mac-app)
CabBus.app: cabbus data/cabbus.svg
	$(CABBY_MAC_APP) CabBus ./cabbus data/cabbus.svg --microphone "To record what you play."

install: cabbus
	install -d $(DESTDIR)$(PREFIX)/bin $(DESTDIR)$(PREFIX)/share/applications $(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps
	install -m 755 cabbus $(DESTDIR)$(PREFIX)/bin/cabbus
	install -m 644 cabbus.desktop $(DESTDIR)$(PREFIX)/share/applications/cabbus.desktop
	install -m 644 data/cabbus.svg $(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps/cabbus.svg
ifeq ($(shell uname -s),Darwin)
	@# (on a Mac: CabBus.app in Applications, opened from Launchpad and the Dock)
	@# (with a Cabby that has cabby-mac-app, 1.114 or newer: else said, and left)
	@if command -v $(CABBY_MAC_APP) > /dev/null 2>&1; then \
		$(MAKE) CabBus.app && mkdir -p $(DESTDIR)$(APPLICATIONS) && rm -rf $(DESTDIR)$(APPLICATIONS)/CabBus.app && \
		cp -R CabBus.app $(DESTDIR)$(APPLICATIONS)/CabBus.app && \
		echo "CabBus is in $(APPLICATIONS): open it from Launchpad or Spotlight (and keep it in the Dock)"; \
	else echo "No CabBus.app: this Cabby hasn't cabby-mac-app (it's in 1.114 and newer)"; fi
endif

uninstall:
	rm -rf $(DESTDIR)$(APPLICATIONS)/CabBus.app
	rm -f $(DESTDIR)$(PREFIX)/bin/cabbus $(DESTDIR)$(PREFIX)/share/applications/cabbus.desktop \
		$(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps/cabbus.svg

.PHONY: all apk check test install uninstall clean

clean:
	rm -f cabbus cabbus.apk
	rm -rf shots CabBus.app

# A newer Cabby: the programs built again with it. Each carries Cabby's
# runtime inside it, so a fix in Cabby (a library's, the gui's) reaches a
# program only when it's built again, not when only Cabby is.
CABBY_BUILT := $(firstword $(shell command -v $(CABBY) 2>/dev/null))
cabbus apk: $(CABBY_BUILT)
