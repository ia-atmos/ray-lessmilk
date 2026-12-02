#!/bin/sh
# The launcher of the twelve ports, to play them in a window.
#
#   tools/play.sh               lists the games
#   tools/play.sh <n|name>      builds the game (if it changed) and plays it
#
# It needs raylib for the desktop: DESKTOP=1 tools/setup.sh builds it in
# ext/raylib/build-desktop (the tests use the build with no screen).

cd "$(dirname "$0")/.."
ROOT=$(pwd)

# the twelve, by their number on the site (tst/<game>/N)
list () {
    for d in games/*/; do
        g=$(basename $d)
        echo "$(cat tst/$g/N) $g"
    done | sort -n
}

if [ -z "$1" ]; then
    list | while read n g; do printf '%2d  %s\n' $n $g; done
    echo "play: tools/play.sh <n|name>"
    exit 0
fi

game=$(list | while read n g; do
    if [ "$1" = "$n" ] || [ "$1" = "$g" ]; then echo $g; fi
done)
[ -n "$game" ] || { echo "play: no game $1 (tools/play.sh lists them)" >&2; exit 1; }

# A window needs raylib built for the desktop, and the environment of every
# game (games/<game>/main.cfg names ext/env-ray) links the raylib with no
# screen of its env.cfg: until env-ray offers a build for a desktop, the
# games run with no screen only (tst/run.sh).
echo "play: no build for a window yet (env-ray: raylib for the desktop)" >&2
exit 1
