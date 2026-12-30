# Cabsettings

Cabpatch's settings, written in [Cabby](https://github.com/cabby-lang/cabby),
in the look of cabbar, CabRider and Cabemu: a card of pages down the left,
the page's settings in the card beside it, and a bar along its foot to save
them.

By Thomas Paul Whalan, with Claude.

## One config, changed where it is

There's no config of its own: every setting is a line of Cabpatch's
`config.cby` (`~/.config/cabpatch/config.cby`), shown faintly under the
setting, and changed there when it's changed here. The rest of the file,
your comments and your own lines, is left as it was. A setting with no line
yet gets one at the end of `main`, before its `return 0`. Saving writes the
file (the one before is kept once, as `config.cby.before-settings`) and has
Cabpatch read it again, as Alt+Shift+r does; if Cabpatch says something's
wrong in it, the bar says what.

## Its look

It's drawn with the desktop's look (Cabby's, `~/.config/cabby/look`, which
Cabpatch writes): in Cabpatch's Cabby style, cards apart and round, the
desktop showing between them; in its minimal style, one window, square and
plain. A change to the look (in Cabsettings, or `cabpatch.look` in
config.cby) shows within a couple of seconds.

## The pages

The pages, in three groups: Cabpatch's own (how it looks and works), the
computer's (its screens, keyboard and mouse, sound, camera and printers),
and the rest.

- **Looks**, in two parts:
  - *Windows*: Cabby style or minimal, the corners, the gap between windows,
    the highlight round the focused one, how see-through windows are, the
    animations, and the colours; and the tiling: smart (each new window
    splits the one you're in) or a master and a stack, and no gaps round a
    window alone. A preview, drawn from the same numbers, shows them as you
    go. (Changing the style writes a new `config.cby` in
    that style, as `cabpatch --new-config` does, yours kept as
    `config.cby.old`; the programs' look changed here goes with it.)
  - *Programs*: the look CabRider, Cabemu, Cabview, cabbar and Cabsettings
    itself are drawn with: cards apart or one window, the cards' corners,
    buttons' and fields' corners, the gap between cards, and its fourteen
    colours (from a palette, or typed as `#rrggbb`). Each is a
    `cabpatch.look` line; "As the style has it" takes them all away. A
    little program in the preview is drawn in it as you go.
- **Background**: the pictures in `/usr/share/backgrounds`,
  `~/.config/backgrounds`, `~/Pictures/Wallpapers` and `~/Pictures`; pick
  one, then where it goes: your desktop (cabbar's wallpaper, started again
  as it's saved), the login screen, or both. The login screen's picture is
  Cabgreet's, `/etc/greetd/current_background.jpg`, everyone's, so saving
  it asks for your password, and copies it there with sudo. The password's
  handed to sudo and forgotten: never written, said or kept.
- **Window rules**: each program's rule (`cabpatch.rule "firefox",
  "workspace 3"`), its options as buttons: floats, no highlight, no title,
  the workspace it opens on, and whether you're taken there. A rule for
  another program: its app id typed, or one of those open now.
- **Keys**: each key bound one to a line, with what it does. Click one,
  press the new keys (Cabpatch is asked to give them to Cabsettings, so a
  key that's already bound, Alt+d, comes here too); keys that are another's
  already offer to swap the two. Alt or Super, held with the others. A key
  of your own: its keys, and the command (`spawn firefox`). Keys bound in a
  loop (the arrows, 1 to 0) are changed in `config.cby` itself.
- **Starting up**: what Cabpatch starts as you log in (`spawn_once` and
  `spawn` lines): each can be turned off (its line commented out, kept to
  turn on again, and the program stopped as it's saved), taken away, or
  another added.
- **Locking**: when the screen locks, the screens go off and the computer
  sleeps, left alone (`cabpatch.idle 300, "lock"`), and whether it locks
  before it sleeps.
- **Screens**: the screens as Cabpatch has them, on a map: drag one to
  where it is beside the others (it's put against the nearest side), and
  click one for its size, refresh and scale (`cabpatch.output`,
  `cabpatch.output_mode`, `cabpatch.output_scale`; Cabpatch's `msg outputs`
  says what they are). A screen made bigger keeps its neighbours beside it.
  Each can be turned (90°, 180°, 270°: `cabpatch.output_rotation`); and
  with a drawing tablet or a touchscreen plugged in, which screen its pen
  or fingers go on (found by itself, a screen, or every screen:
  `cabpatch.pen_screen`, `cabpatch.touch_screen`). A turned screen's pen
  turns with it.
- **Typing and mouse**: whether the keys go to the window the mouse is
  over, the keyboard's layouts, variants and options (XKB's names:
  `us,gr`, `,polytonic`, `grp:ctrl_space_toggle`), how fast the pointer
  moves, natural scrolling, tap to click, left-handed, and the cursor's
  size and theme (`cabpatch.mouse_speed`, `cabpatch.cursor "Adwaita", 32`).
- **Sound**: the speakers or headphones that play and the microphone that
  listens (‹ › between them), how loud each is, and muted or not. Set at
  once, by `pactl` (PipeWire's, or PulseAudio's), which keeps them:
  nothing to save.
- **Camera**: the camera Cabby programs use (`use camera`'s
  `camera.chosen`), what it sees, live, and its own settings
  (brightness, contrast, exposure, focus and the rest it has), changed as
  you watch. Saved in `~/.config/cabby/camera` by the camera's name, and
  set again by Cabpatch as you log in (a camera forgets them when it's
  unplugged). "As it starts" puts them all back.
- **Printers**: CUPS's printers: which is used first (when a program
  doesn't say), a test page, a stopped one started again, and one taken
  away; what's waiting to print, each stoppable; and printers found nearby
  (on the network, or plugged in) to add, driverless (IPP Everywhere: most
  printers since about 2015; an older one that needs a driver is added
  from CUPS's own page, localhost:631). Done at once, and kept by CUPS.
  Adding, starting or taking away a printer is the system's: a member of
  the `lpadmin` group (Debian's first user is) does it straight away;
  anyone else is asked their password, for sudo.
- **Programs**: every program's icon theme (cabbar's, CabRider's, the
  launcher's: Cabby's own `settings.icon_theme`), and each program's own
  settings, as it describes them (`use settings`: a switch, a slider, a
  choice or a box each), the same for every program, so they're learned
  once. Set at once, in the program's own file (`~/.config/PROGRAM/settings`),
  which it reads as it next starts; it changes them there too.
- **Accessibility**: the screen reader (Orca), and programs readable by it.

The search (Ctrl+F) finds a setting by its words. Ctrl+S saves; Ctrl+Z, or
Undo, puts back what's changed since it was last saved.

`cabsettings background` (or `looks`, `rules`, `keys`, `starting`,
`widgets`, `locking`, `screens`, `typing`, `sound`, `camera`, `printers`, `programs`,
`access`) opens at that page. cabbar's control centre's Settings button opens it.

## Building

Cabby 1.99.0 or newer, with SDL 3:

```
make
make test       config.cby's lines changed, and the window run by a script
sudo make install
```

Cabpatch's configs make its window borderless and headerless, as CabRider's
is (`cabpatch.rule "cabsettings", "borderless headerless"`); an older
`config.cby` needs that line added. Choosing new keys for a key that's
already bound needs Cabpatch's `msg pass_next`.

## License

MIT, as Cabby.
