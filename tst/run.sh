#!/bin/sh
# Runs the tests of the port with no screen. Needs tools/setup.sh first.
#
#   tst/run.sh            all tests
#   ASAN=1 tst/run.sh     with the address sanitizer (--debug=asan)
#   GAME=run tst/run.sh   the games of one name only (a glob)
#
# Each program is built by the compiler alone, with the .cfg beside it (the
# environment env-ray, tools/setup.sh):
#
#   ext/ceu-atmos/atmos --emit=exe:<out> games/<game>/main
#
# The originals in the browser have their own test: tst/originals.sh.

cd "$(dirname "$0")/.."
ROOT=$(pwd)
OUT="$ROOT/out/tst"
mkdir -p "$OUT"
FAIL=0
ATMOS="$ROOT/ext/ceu-atmos/atmos"
DEBUG=${ASAN:+--debug=asan}
build () {      # <program, without .atm> <out>
    "$ATMOS" $DEBUG --emit=exe:"$2" "$1"
}

ok ()   { echo "ok   $1"; }
fail () { echo "FAIL $1"; FAIL=1; }

# the semantics of the compiler that the port relies on (doc/compiler.md)
for t in tst/lang/*.atm; do
    n=$(basename $t .atm)
    "$ATMOS" $t > "$OUT/lang-$n.out" 2>&1
    if diff -u tst/lang/$n.out "$OUT/lang-$n.out"; then
        ok "lang $n"
    else
        fail "lang $n"
    fi
done

# the environment
build tst/env/hello "$OUT/hello" || fail "hello (build)"
(cd "$OUT" && RL_FRAMES=70 RL_SHOT=2:hello.png ./hello 2>/dev/null) > "$OUT/hello.out"
if diff -u tst/env/hello.out "$OUT/hello.out" && cmp -s tst/env/hello.png "$OUT/hello.png"; then
    ok hello
else
    fail hello
fi

# the engine: random, images, text (run from the root, as the games)
build tst/env/engine "$OUT/engine" || fail "engine (build)"
RL_FRAMES=2 RL_SHOT=1:"$OUT/engine.png" "$OUT/engine" 2>/dev/null > "$OUT/engine.out"
if diff -u tst/env/engine.out "$OUT/engine.out" && cmp -s tst/env/engine.png "$OUT/engine.png"; then
    ok engine
else
    fail engine
fi

# motion: tweens with the clock of Phaser
build tst/env/motion "$OUT/motion" || fail "motion (build)"
RL_FRAMES=20 "$OUT/motion" 2>/dev/null > "$OUT/motion.out"
if diff -u tst/env/motion.out "$OUT/motion.out"; then
    ok motion
else
    fail motion
fi

# sprite: animations with the clock of Phaser
build tst/env/sprite "$OUT/sprite" || fail "sprite (build)"
RL_FRAMES=45 "$OUT/sprite" 2>/dev/null > "$OUT/sprite.out"
if diff -u tst/env/sprite.out "$OUT/sprite.out"; then
    ok sprite
else
    fail sprite
fi

# the frames of the screens of a run: its SHOTS, and one every EVERY
EVERY=60
frames () {     # <frames> <shots>
    { seq $EVERY $EVERY $1; for f in $2; do echo $f; done; } | sort -nu
}

# a run checked by its screens (no .out): tst/<game>/<run>-<f>.png;
# SAVE=1 stores them as the reference
shots () {      # <game> <run>
    rm -f "$OUT/$1-$2"-*.png
    sh=$(for f in $(frames $FRAMES "$SHOTS"); do printf "%s:%s," $f "$OUT/$1-$2-$f.png"; done)
    RL_FRAMES=$FRAMES RL_SEED=$SEED RL_FPS=$FPS RL_INPUT=$INPUT RL_SHOT=${sh%,} "$OUT/$1" 2>"$OUT/$1-$2.err" >/dev/null
    st=$?
    [ $st = 0 ] || return 1
    for f in $(frames $FRAMES "$SHOTS"); do
        [ -n "$SAVE" ] && cp "$OUT/$1-$2-$f.png" tst/$1/$2-$f.png
        cmp -s tst/$1/$2-$f.png "$OUT/$1-$2-$f.png" || { echo "  screen $f differs"; return 1; }
    done
}

# the games: each run against the trace of the original (tools/compare.sh),
# or against its screens
for dir in games/${GAME:-*}/; do
    g=$(basename $dir)
    build games/$g/main "$OUT/$g" || { fail "$g (build)"; continue; }
    for run in tst/$g/*.run; do
        r=$(basename $run .run)
        FRAMES=600; SEED=1; FPS=60; INPUT=; SHOTS=
        . "./$run"
        if [ ! -f tst/$g/$r.out ]; then
            if shots $g $r; then ok "$g $r"; else fail "$g $r (exit $st)"; fi
            continue
        fi
        RL_FRAMES=$FRAMES RL_SEED=$SEED RL_FPS=$FPS RL_INPUT=$INPUT "$OUT/$g" 2>"$OUT/$g-$r.err" > "$OUT/$g-$r.out"
        st=$?
        if [ $st = 0 ] && cmp -s tst/$g/$r.out "$OUT/$g-$r.out"; then
            ok "$g $r"
        else
            fail "$g $r (exit $st)"
            diff tst/$g/$r.out "$OUT/$g-$r.out" | head -4
            grep -m3 "ERROR\|SUMMARY" "$OUT/$g-$r.err"
        fi
    done
done

exit $FAIL
