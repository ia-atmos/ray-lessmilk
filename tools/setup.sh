#!/bin/sh
# Fetches and builds, in ext/ (ignored by git), what the port needs:
#
#   ext/originals     a copy of lessmilk.com (leokaplan/lessmilk): the original
#                     games in www.lessmilk.com/games/<n>/, with the assets of
#                     assets/<n>/ copied next to them, and Phaser
#   ext/student       the first port to Atmos (jessicacoliveira/atmos-lessmilk)
#   ext/ceu-atmos     the Atmos compiler, at LANG_REV: ext/ceu-atmos/atmos
#   ext/env-ray       the environment (ia-atmos/env-ray), which the .cfg of
#                     each program names; with its raylib 6.2 and its patch
#                     (the test mode), built for the platform with no screen
#                     in ext/env-ray/ext/raylib/build-mem, where its env.cfg
#                     looks for it
#
# It may run again: what is already there is kept, and only rebuilt.

set -e
cd "$(dirname "$0")/.."
ROOT=$(pwd)
mkdir -p ext

RAYLIB_TAG=6.2
LANG_REV=2bbc8ab6        # the compiler the port is tested with (2026-12-17: pub as the self reference)
ENVRAY_REV=963697a       # main, 2026-12-13 (push/pop matrix, draw_text_pro, font_metrics)
ORIGINALS_REV=bf5ef89
STUDENT_REV=3e24458

clone () {  # <repo> <dir> [rev]
    if [ ! -d "ext/$2" ]; then
        git clone -q "https://github.com/$1" "ext/$2"
        [ -n "$3" ] && git -C "ext/$2" checkout -q "$3"
    fi
    return 0
}

clone leokaplan/lessmilk             originals $ORIGINALS_REV
clone jessicacoliveira/atmos-lessmilk student   $STUDENT_REV
clone ia-atmos/lang            ceu-atmos $LANG_REV
clone ia-atmos/env-ray         env-ray   $ENVRAY_REV

make -s -C ext/ceu-atmos >/dev/null

# the raylib of the environment, with its patch, only (its tools/setup.sh
# would also fetch a compiler of its own and its original games)
RL=ext/env-ray/ext/raylib
if [ ! -d $RL ]; then
    git -c advice.detachedHead=false clone -q --depth 1 --branch $RAYLIB_TAG https://github.com/raysan5/raylib $RL
fi
if ! git -C $RL apply --check --reverse "$ROOT/ext/env-ray/tools/raylib.patch" 2>/dev/null; then
    git -C $RL checkout -q -- .
    git -C $RL apply "$ROOT/ext/env-ray/tools/raylib.patch"
fi
mkdir -p $RL/build-mem
make -s -C $RL/src PLATFORM=PLATFORM_MEMORY CUSTOM_CFLAGS=-O2 \
    RAYLIB_RELEASE_PATH="$ROOT/$RL/build-mem" -j4 >/dev/null 2>&1 \
    || { echo "setup: raylib failed to build" >&2; exit 1; }

# the bugs of the originals that the ports do not reproduce (safety, or tied
# to JavaScript), fixed in this local copy for the checks only, one patch
# per game (doc/relaxed.md)
for f in tools/original/fixes/*.patch; do
    [ -f "$f" ] || continue
    if ! git -C ext/originals apply --check --reverse "$ROOT/$f" 2>/dev/null; then
        git -C ext/originals apply "$ROOT/$f"
    fi
done

# the originals load their assets from next to them: the copy of the site
# has them only for games 1 and 2
for n in $(seq 1 12); do
    cp -r assets/$n/. ext/originals/www.lessmilk.com/games/$n/
done

echo "setup: ok"
