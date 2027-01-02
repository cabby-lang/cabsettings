#!/bin/sh
# Cabsettings' tests, with no screen:
#
#  1. config.cby's lines read and changed (tests/conf.cby, on tests/config.cby,
#     Cabpatch's Cabby style's);
#  2. its window, run by a script on a copy of it: a slider, a picture, a
#     key, the keyboard's layouts, each saved and found in the file;
#  3. and with a pretend Cabpatch running (tests/fake_cabpatch.py), saying
#     what screens and windows there are: the programs' look, window rules,
#     the screens, and what starts with it, saved, and Cabpatch told to
#     read them again.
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
# (only the test's pictures for the background: not this computer's, in /usr/share/backgrounds)
export CABSETTINGS_PICTURES=$HOME/Pictures
unset CABPATCH_CONFIG WAYLAND_DISPLAY
# (not the Cabpatch you're using, if you are: none, till one's pretended)
export CABPATCH_SOCKET=$WORK/no-cabpatch.sock
mkdir -p "$HOME/Pictures" "$XDG_CONFIG_HOME/cabpatch"
for N in 1 2 3; do cp "$HERE/hills.png" "$HOME/Pictures/hills-$N.png"; done
fresh() { sed 's#/usr/share/backgrounds/BG1.jpg#~/Pictures/hills-1.png#' "$HERE/config.cby" >"$XDG_CONFIG_HOME/cabpatch/config.cby"; }
CONFIG=$XDG_CONFIG_HOME/cabpatch/config.cby
window() { CABBY_GUI_SCRIPT="wait 300; $2 close" env -u SDL_VIDEO_DRIVER "$APP" $1 2>&1 | grep -v '^cabpatch:' || true; }

fresh
out=$(window looks "$(shot looks) press 1 736 300; wait 50; press 1 772 546; wait 50; $(shot looks-changed) press-key Ctrl+S; wait 50;")
grep -q "^	cabpatch.gap 30$" "$CONFIG" || fail "the gap's slider, saved: $(grep gap "$CONFIG")"
grep -q "^	cabpatch.menu_fade 0.3$" "$CONFIG" || fail "windows faint behind a menu, saved: $(grep menu_fade "$CONFIG")"
grep -q "^	cabpatch.corners 10$" "$CONFIG" || fail "the rest as it was"
[ -f "$CONFIG.before-settings" ] || fail "the config as it was, kept"
echo "$out" | grep -q "said: Saved: Cabpatch isn't running" || fail "said it was saved: $out"
echo "ok   Looks: a slider and the windows behind a menu, saved, the rest as it was"

fresh
window looks "press 1 1088 430; wait 50; press 1 1109 493; wait 50; $(shot looks-tiling) press-key Ctrl+S; wait 50;" >/dev/null
grep -q '^	cabpatch.layout "master"$' "$CONFIG" || fail "the tiling, master and stack: $(grep layout "$CONFIG")"
grep -q '^	cabpatch.smart_gaps false$' "$CONFIG" || fail "gaps round one alone: $(grep smart_gaps "$CONFIG")"
echo "ok   Looks: the tiling (master and stack), and gaps round a window alone, saved"
# half a screen: the pages as icons, the tiling under the rest (no preview)
fresh
(CABSETTINGS_SIZE=930x1000 window looks "$(shot looks-narrow) press 1 839 896; wait 50; press-key Ctrl+S; wait 50;" >/dev/null) || exit 1
grep -q '^	cabpatch.layout "master"$' "$CONFIG" || fail "half a screen: the tiling, under the rest: $(grep layout "$CONFIG")"
echo "ok   half a screen: the pages as icons, and Looks' tiling under the rest"
# the colours: a dark scheme chosen (Slate), with the light one (Daylight),
# in place of the config's four colour lines
fresh
(CABSETTINGS_SIZE=1180x1000 window looks "press 1 729 733; wait 50; $(shot looks-scheme) press-key Ctrl+S; wait 50;" >/dev/null) || exit 1
grep -q '^	cabpatch.scheme "daylight", "slate"$' "$CONFIG" || fail "the dark colours, saved: $(grep scheme "$CONFIG")"
! grep -q '^	cabpatch.color ' "$CONFIG" || fail "the colour lines the scheme's now: $(grep 'cabpatch.color' "$CONFIG")"
echo "ok   Looks: the dark colours (a scheme), saved, in place of colours of its own"
# a light scheme chosen (Silver, the Mac's greys), the dark one kept
fresh
(CABSETTINGS_SIZE=1180x1000 window looks "press 1 729 733; wait 50; press 1 655 684; wait 50; $(shot looks-light) press-key Ctrl+S; wait 50;" >/dev/null) || exit 1
grep -q '^	cabpatch.scheme "silver", "slate"$' "$CONFIG" || fail "the light colours, saved, the dark kept: $(grep scheme "$CONFIG")"
echo "ok   Looks: the light colours (Silver), saved, the dark ones kept"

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
window typing "press 1 841 238; wait 50; press 1 1082 238; wait 50; $(shot typing-cabby) press-key Ctrl+S; wait 50;" >/dev/null
grep -q 'cabpatch.keyboard "us,cabby,cabby", ",greek,oldenglish", "grp:ctrl_space_toggle"' "$CONFIG" || fail "Cabby's keyboards, Greek and Old English, with Ctrl+Space: $(grep keyboard "$CONFIG")"
echo "ok   Typing: Cabby's Greek and Old English keyboards turned on, Ctrl+Space between them"

fresh
out=$(window background "wait 200; press 1 465 181; press 1 1000 212; wait 50; $(shot background-login) press-key Ctrl+S; wait 50; caps on; text secret; $(shot password-caps) caps off; wait 50; $(shot password) wait 50;")
echo "$out" | grep -q "password asked: true" || fail "the login screen's picture: the password asked for: $out"
grep -q 'hills-2.png' "$CONFIG" || fail "the desktop's saved before it's asked"
echo "$out" | grep -q secret && fail "the password said: $out"
echo "ok   Background: the login screen's picture asks for the password (and it's never said)"

# the login screen's colors: Light, saved with the password (a pretend
# sudo, that takes "right"), into its settings (a pretend /etc), the
# other lines kept
fresh
mkdir -p "$WORK/etc/greetd" "$WORK/etc/cabgreet" "$WORK/sudo"
printf 'wallpaper /etc/greetd/current_background.jpg\n# scheme mocha\n' >"$WORK/etc/cabgreet/settings"
printf '#!/bin/sh\nread P\nshift 4\n[ "$P" = right ] || { echo "Sorry, try again."; exit 1; }\nexec "$@"\n' >"$WORK/sudo/sudo"
chmod +x "$WORK/sudo/sudo"
(export CABSETTINGS_ETC=$WORK/etc PATH=$WORK/sudo:$PATH; window background "wait 200; press 1 1093 267; wait 50; $(shot login-colors) press-key Ctrl+S; wait 50; text right; press-key Return; pause 1500; wait 50; $(shot login-colors-saved)" >"$WORK/colors") || exit 1
grep -q '^scheme daylight$' "$WORK/etc/cabgreet/settings" || fail "the login screen's colors: light, saved ($(cat "$WORK/etc/cabgreet/settings"); $(cat "$WORK/colors"))"
grep -q '^wallpaper /etc/greetd/current_background.jpg$' "$WORK/etc/cabgreet/settings" || fail "the login screen's settings: its other lines kept"
echo "ok   Background: the login screen's colors, Light, saved with the password (its other settings kept)"

fresh
window typing "press 1 969 540; press 1 872 480; wait 50; press-key Ctrl+S; wait 50;" >/dev/null
grep -q '^	cabpatch.cursor "default", 32$' "$CONFIG" || fail "the cursor's size: $(grep cursor "$CONFIG")"
grep -q '^	cabpatch.natural_scrolling true$' "$CONFIG" || fail "natural scrolling: $(grep natural "$CONFIG")"
echo "ok   the mouse: natural scrolling, and the cursor's size"

fresh
window locking "press 1 806 174; press 1 875 236; wait 50; $(shot locking) press-key Ctrl+S; wait 50;" >/dev/null
grep -q '^	cabpatch.idle 300, "lock"$' "$CONFIG" && grep -q '^	cabpatch.idle 600, "screens off"$' "$CONFIG" || fail "locked after 5 minutes, the screens off after 10: $(grep idle "$CONFIG")"
echo "ok   Locking: after five minutes, and the screens off after ten"

# ---- 3. with a pretend Cabpatch, listening as Cabpatch does
export CABPATCH_SOCKET=$WORK/cabpatch.sock
TOLD=$WORK/told
python3 "$HERE/fake_cabpatch.py" "$CABPATCH_SOCKET" "$TOLD" &
FAKE=$!
trap 'kill $FAKE 2>/dev/null; rm -rf "$WORK"' EXIT
n=0
until [ -S "$CABPATCH_SOCKET" ]; do
	[ "$n" -lt 50 ] || fail "the pretend Cabpatch didn't start"
	sleep 0.1
	n=$((n + 1))
done
# (a program turned off is stopped with pkill: here, only said)
mkdir -p "$WORK/bin"
printf '#!/bin/sh
echo "pkill $*" >>"%s/stopped"
' "$WORK" >"$WORK/bin/pkill"
chmod +x "$WORK/bin/pkill"
export PATH=$WORK/bin:$PATH

fresh
: >"$TOLD"
out=$(window looks "press 1 750 91; wait 50; press 1 742 424; wait 50; $(shot programs) press 1 1064 426; press 1 760 175; wait 50; $(shot programs-changed) press-key Ctrl+S; wait 50;")
grep -q '^	cabpatch.look "accent", "#f38ba8"$' "$CONFIG" || fail "the programs' accent: $(grep look "$CONFIG")"
grep -q '^	cabpatch.look "cards", "no"$' "$CONFIG" || fail "the programs' cards, one window: $(grep look "$CONFIG")"
grep -q '^reload$' "$TOLD" || fail "Cabpatch told to read it again: $(cat "$TOLD")"
echo "$out" | grep -q "said: Saved: Cabpatch has read it again" || fail "said so: $out"
echo "ok   Looks, the programs': a colour and their cards, saved, and Cabpatch told"

fresh
window rules "$(shot rules) press 1 769 176; press 1 365 634; press 1 581 595; wait 50; $(shot rules-changed) press-key Ctrl+S; wait 50;" >/dev/null
grep -q '^	cabpatch.rule "cabrider", "borderless headerless float"$' "$CONFIG" || fail "a rule's option: $(grep rule "$CONFIG")"
grep -q '^	cabpatch.rule "firefox", "border"$' "$CONFIG" || fail "a rule for a program open now: $(grep rule "$CONFIG")"
fresh
window rules "press 1 1033 176; wait 50; $(shot rules-workspaces) press 1 1004 176; wait 50; press-key Ctrl+S; wait 50;" >/dev/null
grep -q '^	cabpatch.rule "cabrider", "borderless headerless workspace ' "$CONFIG" || fail "a rule's workspace: $(grep rule "$CONFIG")"
echo "ok   Window rules: an option, a workspace, and a rule for a program that's open"

fresh
window screens "press 1 908 432; wait 50; press 1 746 218; wait 50; press 1 704 371; wait 50; press 1 980 494; wait 50; press 1 1110 557; wait 50; $(shot screens) press-key Ctrl+S; wait 50;" >/dev/null
grep -q '^	cabpatch.output_scale "eDP-1", 1$' "$CONFIG" || fail "a screen's scale: $(grep output "$CONFIG")"
grep -q '^	cabpatch.output_mode "HDMI-A-1", "1920x1080@60"$' "$CONFIG" || fail "a screen's size, smaller: $(grep output "$CONFIG")"
grep -q '^	cabpatch.output_rotation "HDMI-A-1", 90$' "$CONFIG" || fail "a screen turned: $(grep output "$CONFIG")"
grep -q '^	cabpatch.output "eDP-1", 0, 0$' "$CONFIG" && grep -q '^	cabpatch.output "HDMI-A-1", 1920, 0$' "$CONFIG" || fail "the screens beside each other, the bigger one's neighbour moved along: $(grep output "$CONFIG")"
grep -q '^	cabpatch.pen_screen "eDP-1"$' "$CONFIG" || fail "the pen's screen: $(grep pen "$CONFIG")"
echo "ok   Screens: a scale, a size and a turn, their places kept beside each other, and the pen's screen"

fresh
rm -f "$WORK/stopped"
window starting "press 1 1058 228; press 1 300 632; text nm-applet --indicator; press-key Return; wait 50; $(shot starting) press-key Ctrl+S; wait 50;" >/dev/null
grep -q '^	// cabpatch.spawn_once "cabbar"$' "$CONFIG" || fail "one turned off: $(grep spawn "$CONFIG")"
grep -q '^	cabpatch.spawn_once "nm-applet --indicator"$' "$CONFIG" || fail "one added: $(grep spawn "$CONFIG")"
grep -q "pkill -x -f -- cabbar" "$WORK/stopped" || fail "the one turned off, stopped: $(cat "$WORK/stopped" 2>/dev/null)"
echo "ok   Starting up: one turned off (and stopped), one added"

# widgets: two turned on (the second under the first, in its corner),
# one moved to another corner; then one turned off, kept commented
fresh
mkdir -p "$WORK/widgets"
for W in clock month note; do
	printf '// %s.cby -- a widget: a %s for the tests\n\nuse widgets\n\t\twidgets.place self, "top right"\n\t\tset_size 280, 128\n' "$W" "$W" >"$WORK/widgets/$W.cby"
done
(CABPATCH_WIDGETS=$WORK/widgets window widgets "press 1 1050 168; wait 50; press 1 1050 276; wait 50; press 1 462 325; wait 50; $(shot widgets) press-key Ctrl+S; wait 50;" >/dev/null) || exit 1
grep -q '^	cabpatch.widget "clock", "top right"$' "$CONFIG" || fail "a widget turned on, where it says it goes: $(grep widget "$CONFIG")"
grep -q '^	cabpatch.widget "month", "bottom left"$' "$CONFIG" || fail "a widget turned on, moved to the bottom left: $(grep widget "$CONFIG")"
(CABPATCH_WIDGETS=$WORK/widgets window widgets "press 1 1050 168; wait 50; press-key Ctrl+S; wait 50;" >/dev/null) || exit 1
grep -q '^	// cabpatch.widget "clock", "top right"$' "$CONFIG" || fail "a widget turned off, kept: $(grep widget "$CONFIG")"
echo "ok   Widgets: turned on, put in a corner, turned off"

# the camera (Cabby's pretend one, alone: not a webcam of this computer's,
# which came first in the list): brightness right up, an automatic
# exposure switched off, saved in Cabby's own camera file, by its name
fresh
out=$(CABBY_CAMERA_TEST=only window camera "pause 200; wait 100; press 1 735 230; wait 50; press 1 790 368; wait 50; $(shot camera) press-key Ctrl+S; wait 50;")
grep -q "^chosen Test pattern$" "$XDG_CONFIG_HOME/cabby/camera" || fail "the camera chosen, kept: $(cat "$XDG_CONFIG_HOME/cabby/camera" 2>/dev/null)"
grep -q "^keep Test pattern	brightness	6[0-4]$" "$XDG_CONFIG_HOME/cabby/camera" && grep -q "^keep Test pattern	auto_exposure	0$" "$XDG_CONFIG_HOME/cabby/camera" || fail "its settings, kept: $(cat "$XDG_CONFIG_HOME/cabby/camera" 2>/dev/null)"
echo "$out" | grep -q "said: Saved" || fail "said it was saved: $out"
echo "ok   Camera: its brightness and exposure changed, and kept by its name"

# sound (a pretend pactl): the next speakers (headphones) chosen, made
# louder, and the microphone muted: each set at once
mkdir -p "$WORK/pactl"
ln -sf "$HERE/fake_pactl.py" "$WORK/pactl/pactl"
export PACTL_STATE=$WORK/pactl/state
rm -f "$PACTL_STATE"
(PATH=$WORK/pactl:$PATH window sound "press 1 1110 203; wait 50; press 1 1024 264; wait 50; press 1 1109 550; wait 50; $(shot sound)" >/dev/null) || exit 1
python3 - "$PACTL_STATE" <<'PY' || fail "sound: $(cat "$PACTL_STATE" 2>/dev/null)"
import json, sys
st = json.load(open(sys.argv[1]))
assert st["sink"] == "bluez_output.headphones", st["sink"]
assert [d["level"] for d in st["sinks"] if d["name"] == "bluez_output.headphones"][0] in range(78, 83)
assert [d["mute"] for d in st["sources"] if d["name"] == "alsa_input.mic"][0] is True
PY
echo "ok   Sound: headphones chosen, louder, and the microphone muted, at once"

# printers (a pretend CUPS): another used first, a test page, a job
# stopped, and a printer found nearby added; then, CUPS saying it's the
# system's, a stopped one started again with the password (sudo's)
mkdir -p "$WORK/cups"
for N in lpstat lpoptions lp cancel lpinfo lpadmin cupsenable sudo; do ln -sf "$HERE/fake_cups.py" "$WORK/cups/$N"; done
export CUPS_STATE=$WORK/cups/state CABSETTINGS_TEST_PAGE=$WORK/cups/testprint
echo "a test page" >"$CABSETTINGS_TEST_PAGE"
rm -f "$CUPS_STATE"
out=$(PATH=$WORK/cups:$PATH window printers "press 1 868 265; wait 50; press 1 976 203; wait 50; press 1 1080 361; wait 50; press 1 1053 461; pause 800; wait 100; $(shot printers) press 1 1080 523; wait 50;")
python3 - "$CUPS_STATE" <<'PY' || fail "printers: $(cat "$CUPS_STATE" 2>/dev/null)"
import json, sys
st = json.load(open(sys.argv[1]))
assert st["default"] == "Kitchen", st["default"]
assert st["printed"] and st["printed"][0]["printer"] == "Office", st["printed"]
assert [j["id"] for j in st["jobs"]] == ["Office-13"], st["jobs"]
added = [p for p in st["printers"] if p["uri"].startswith("dnssd://Canon")]
assert added and added[0]["name"] == "Canon_MF640C_Series" and added[0]["said"] == "Canon MF640C Series" and not added[0]["stopped"], st["printers"]
assert "-m everywhere" in [s for s in st["said"] if s.startswith("lpadmin -p")][0]
PY
echo "$out" | grep -q "said: Canon MF640C Series added" || fail "said it was added: $out"
echo "ok   Printers: another used first, a test page, a job stopped, and one found nearby added"
rm -f "$CUPS_STATE"
out=$(CUPS_FORBID=1 PATH=$WORK/cups:$PATH window printers "press 1 756 265; wait 50; text wrong; press-key Return; pause 400; wait 100; text secret; press-key Return; pause 400; wait 100;")
python3 - "$CUPS_STATE" <<'PY' || fail "printers, with the password: $(cat "$CUPS_STATE" 2>/dev/null)"
import json, sys
st = json.load(open(sys.argv[1]))
assert [p["stopped"] for p in st["printers"] if p["name"] == "Kitchen"] == [False], st["printers"]
assert len([s for s in st["said"] if s.startswith("sudo")]) == 2, st["said"]
PY
echo "$out" | grep -q "said: HP LaserJet P1102 started again" || fail "said it was started: $out"
echo "$out" | grep -q secret && fail "the password said: $out"
echo "ok   Printers: CUPS saying no, a stopped one started again with the password (a wrong one first)"

# programs' own settings (as tests/described says them), and the icon
# theme every program's: the next theme, a switch, and a choice, each in
# its own file at once
mkdir -p "$WORK/share/icons/Alpha" "$WORK/share/icons/Beta"
printf '[Icon Theme]\nName=Alpha\nDirectories=48x48/apps\n' >"$WORK/share/icons/Alpha/index.theme"
printf '[Icon Theme]\nName=Beta\nDirectories=48x48/apps\n' >"$WORK/share/icons/Beta/index.theme"
# (nothing written until it's saved: Undo puts them back)
(CABBY_SETTINGS_DIRS=$HERE/described XDG_DATA_DIRS=$WORK/share window programs "press 1 1110 203; wait 50; press 1 1110 425; wait 50; press-key Ctrl+Z; wait 50;" >/dev/null) || exit 1
[ -f "$XDG_CONFIG_HOME/cabby/settings" ] || [ -f "$XDG_CONFIG_HOME/cabemu/settings" ] && fail "a program's setting written before it was saved"
out=$(CABBY_SETTINGS_DIRS=$HERE/described XDG_DATA_DIRS=$WORK/share window programs "press 1 1110 203; wait 50; press 1 1110 425; wait 50; press 1 1109 586; wait 50; $(shot programs-page) press-key Ctrl+S; wait 50;")
echo "$out" | grep -q "said: Saved: each program has it as it next starts" || fail "said it was saved: $out"
grep -q "^icons Alpha$" "$XDG_CONFIG_HOME/cabby/settings" || fail "the icon theme, the next: $(cat "$XDG_CONFIG_HOME/cabby/settings" 2>/dev/null)"
grep -q "^kept 100000$" "$XDG_CONFIG_HOME/cabemu/settings" || fail "Cabemu's lines kept, the next choice: $(cat "$XDG_CONFIG_HOME/cabemu/settings" 2>/dev/null)"
grep -q "^hidden yes$" "$XDG_CONFIG_HOME/cabrider/settings" || fail "CabRider's hidden files, switched on: $(cat "$XDG_CONFIG_HOME/cabrider/settings" 2>/dev/null)"
echo "ok   Programs: the icon theme, and each program's own settings, saved in their own files (and nothing before Save)"
