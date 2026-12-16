#!/bin/sh
# What Cabsettings' tests need, on Arch: Cabby's build (with SDL 3 for gui)
# and a font; and Python, for the pretend Cabpatch its tests talk to.
set -eu
pacman -Syu --noconfirm --needed base-devel clang llvm git libffi pkgconf sdl3 ttf-dejavu python
