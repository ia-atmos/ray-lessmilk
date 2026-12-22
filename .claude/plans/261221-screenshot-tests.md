# Goal

- Drop the trace: `Tracer`, `Screens`, `G`
- Check the ports by screenshots only
- Pilot: `games/run`; then the other 11

# Decided (2026-12-21)

- Pilot on `run` first
- Constants in `_G.C = &[...]` (constant table)
    - checked: `set _G.C.W = 1` fails, "constant table"
- No more automatic check against the originals
    - fidelity already done; kept in a branch `traced`

# Done (pilot, 2026-12-21)

- `tst/run.sh`: a run with no `.out` compares PNGs
    - shots: `SHOTS` of the `.run`, plus every 60 frames
    - `SAVE=1` stores the reference
- `tst/run/*.png`: 68 references (1.1 MB), from the traced code
    - `tst/run/*.out` removed
- `games/run`
    - `common.atm` removed; `_G.C` set in `main.atm`
    - `main.atm`: direct loop, no `Screens`, no `Tracer`
    - `play.atm`: `score` local, no `trace`
    - `over.atm`, `enemy.atm`: read `_G.C`
- `GAME=run tst/run.sh`: 3 runs ok, same 68 screens
- `tools/bench.py`: no `.out`, no check of the trace
- `tools/compare.sh`: no `.out`, only the side-by-side screens
    - both not executed: no `node` in this machine
- `over.atm`, `play.atm`: unused `game` and `SND` removed
- `.gitignore`: `*.swp`

# Pending

- Branch `traced` at the commit before the pilot (by the author)
- `README.md:64`: "Same as the original" for `run`
- `doc/fidelity.md`: screens replace traces
- Then: the other 11 games, same steps

# Open

- `lib/game.atm`: remove `Trace`, `Traced`, `Tracer` after all 12
- `doc/screens-labels.md`: obsolete after all 12
