#!/bin/sh
# Cabsettings' tests, with no screen:
#
#  1. config.cby's lines read and changed (tests/conf.cby, on tests/config.cby,
#     Cabpatch's Cabby style's);
#  2. its window, run by a script on a copy of it: a slider, a picture, a
#     key, the keyboard's layouts, each saved and found in the file.
#
#   tests/run.sh ./cabsettings [where-to-put-the-pictures]
set -eu
# (the Cabby style's look, whatever this computer's is: tests/look)
export CABBY_LOOK="$(cd "$(dirname "$0")" && pwd)/look"
APP=${1:-./cabsettings}
case $APP in /*) ;; *) APP=$PWD/$APP ;; esac
SHOTS=${2:-}
HERE=$(cd "$(dirname "$0")" && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
fail() { echo "FAIL: $*"; exit 1; }
shot() { [ -n "$SHOTS" ] && echo "shot $SHOTS/$1.png;" || true; }

# ---- 1. config.cby's lines
out=$(cd "$HERE/.." && cabby tests/conf.cby 2>&1)
echo "$out" | grep -q FAIL && { echo "$out"; fail "config.cby's lines"; }
echo "ok   config.cby's lines: $(echo "$out" | grep -c '^ok') things read and changed"

# ---- 2. its window (a script's points are the canvas's: the window's
# less its 12 pixel margin)
export HOME=$WORK/home XDG_CONFIG_HOME=$WORK/config
unset CABPATCH_CONFIG WAYLAND_DISPLAY
mkdir -p "$HOME/Pictures" "$XDG_CONFIG_HOME/cabpatch"
for N in 1 2 3; do cp "$HERE/hills.png" "$HOME/Pictures/hills-$N.png"; done
fresh() { sed 's#/usr/share/backgrounds/BG1.jpg#~/Pictures/hills-1.png#' "$HERE/config.cby" >"$XDG_CONFIG_HOME/cabpatch/config.cby"; }
CONFIG=$XDG_CONFIG_HOME/cabpatch/config.cby
window() { CABBY_GUI_SCRIPT="wait 300; $2 close" env -u SDL_VIDEO_DRIVER "$APP" $1 2>&1 | grep -v '^cabpatch:' || true; }

fresh
out=$(window looks "$(shot looks) press 1 736 300; wait 50; $(shot looks-changed) press-key Ctrl+S; wait 50;")
grep -q "^	cabpatch.gap 30$" "$CONFIG" || fail "the gap's slider, saved: $(grep gap "$CONFIG")"
grep -q "^	cabpatch.corners 10$" "$CONFIG" || fail "the rest as it was"
[ -f "$CONFIG.before-settings" ] || fail "the config as it was, kept"
echo "$out" | grep -q "said: Saved: Cabpatch isn't running" || fail "said it was saved: $out"
echo "ok   Looks: a slider, saved, the rest as it was"

fresh
window background "wait 200; $(shot background) press 1 465 181; wait 50; $(shot background-chosen) press-key Ctrl+S; wait 50;" >/dev/null
grep -q 'cabpatch.spawn_once "cabbar wallpaper ~/Pictures/hills-2.png"' "$CONFIG" || fail "a picture for the desktop: $(grep wallpaper "$CONFIG")"
echo "ok   Background: a picture for the desktop, saved"

fresh
window keys "$(shot keys) press 1 488 178; press-key Alt+B; wait 50; $(shot keys-changed) press-key Ctrl+S; wait 50;" >/dev/null
grep -q 'cabpatch.bind Mod + "+b", "spawn " + Terminal' "$CONFIG" || fail "a key changed: $(grep 'Terminal$' "$CONFIG")"
fresh
out=$(window keys "press 1 488 178; press-key Alt+D; wait 50; $(shot keys-clash) press 1 741 219; wait 50; press-key Ctrl+S; wait 50;")
grep -q 'cabpatch.bind Mod + "+d", "spawn " + Terminal' "$CONFIG" && grep -q 'cabpatch.bind Mod + "+Return", PROGRAMS' "$CONFIG" || fail "a clash, swapped: $(grep 'PROGRAMS$\|Terminal$' "$CONFIG")"
echo "ok   Keys: new keys for one, and a clash swapped"

fresh
window typing "press 1 300 300; text us,gr; press-key Return; wait 50; $(shot typing) press-key Ctrl+S; wait 50;" >/dev/null
grep -q 'cabpatch.keyboard "us,gr", "", ""' "$CONFIG" || fail "the keyboard's layouts, a line of their own: $(grep keyboard "$CONFIG")"
echo "ok   Typing: the keyboard's layouts, a line added"

fresh
out=$(window background "wait 200; press 1 465 181; press 1 1000 212; wait 50; $(shot background-login) press-key Ctrl+S; wait 50; text secret; $(shot password) wait 50;")
echo "$out" | grep -q "password asked: true" || fail "the login screen's picture: the password asked for: $out"
grep -q 'hills-2.png' "$CONFIG" || fail "the desktop's saved before it's asked"
echo "$out" | grep -q secret && fail "the password said: $out"
echo "ok   Background: the login screen's picture asks for the password (and it's never said)"
