# Cabsettings: Cabpatch's settings, in Cabby.
#
#   make            cabsettings, compiled
#   make check      type- and ownership-check it, and its style
#   make test       its tests (tests/run.sh): config.cby's lines, and its
#                   window run by a script with no screen
#   make install    into $(PREFIX)/bin, with a .desktop file
#   make uninstall  takes them out again
#
# Needs Cabby 1.99.0 or newer (the settings library; camera).

CABBY   ?= cabby
PREFIX  ?= /usr/local
SOURCES := $(wildcard src/*.cby)

all: cabsettings

cabsettings: $(SOURCES)
	$(CABBY) -c src/cabsettings.cby -o $@

check:
	$(CABBY) --check src/cabsettings.cby
	$(CABBY) --style src/cabsettings.cby
	$(CABBY) --check tests/conf.cby

test: cabsettings
	tests/run.sh ./cabsettings

install: cabsettings
	install -Dm755 cabsettings $(DESTDIR)$(PREFIX)/bin/cabsettings
	install -Dm644 cabsettings.desktop $(DESTDIR)$(PREFIX)/share/applications/cabsettings.desktop

uninstall:
	rm -f $(DESTDIR)$(PREFIX)/bin/cabsettings $(DESTDIR)$(PREFIX)/share/applications/cabsettings.desktop

clean:
	rm -f cabsettings

.PHONY: all check test install uninstall clean

# A newer Cabby: the programs built again with it. Each carries Cabby's
# runtime inside it, so a fix in Cabby (a library's, the gui's) reaches a
# program only when it's built again, not when only Cabby is.
CABBY_BUILT := $(firstword $(shell command -v $(CABBY) 2>/dev/null))
cabsettings: $(CABBY_BUILT)
