# Sizes, mechanisms, C left

The measures of section 10 of `PORTS.md` (lang) that are about the code,
2026-12-16. The sizes per game, original against port, are in
[table.md](table.md); this file adds the totals, the mechanisms of Atmos the
port uses, the C it keeps, and the defects of the originals.

## Sizes

Counted by `tools/count.py` (no blank lines, no comments, no trace, no
lines that import; `--imports` counts those).

| Part | Lines | Tokens |
|------|------:|-------:|
| The twelve games, JavaScript (`js/` of each) | 3287 | 37669 |
| The twelve games, Atmos (`games/`, without the data of Dark Blue and The Three Hearts) | 3630 | 30320 |
| The same, with the lines that import | 4152 | 36511 |
| The library of the port (`lib/`), what Phaser did | 2376 | 21732 |

Phaser itself (1.1.3 to 2.0.2) is not counted: the port redoes only what
the games use of it.

## Mechanisms

Occurrences in the code, by `tools/mechanisms.py` (no comments, no trace).
`spawn` counts tasks spawned alone, into pools and as blocks; `loop on`
(an await in each turn) is not counted.

| Game | await | par | watching | spawn | tasks | emit | defer | mute |
|------|------:|----:|---------:|------:|------:|-----:|------:|-----:|
| Run! | 14 | 1 | 0 | 10 | 1 | 0 | 1 | 0 |
| Pixel War | 16 | 0 | 0 | 15 | 1 | 0 | 0 | 0 |
| Box Jump | 5 | 0 | 0 | 7 | 2 | 0 | 1 | 1 |
| Man vs Penguins | 16 | 0 | 0 | 18 | 3 | 4 | 1 | 0 |
| Fill the Holes | 9 | 0 | 0 | 19 | 2 | 0 | 0 | 0 |
| Princess Quest | 9 | 0 | 0 | 14 | 6 | 0 | 1 | 0 |
| Connected | 16 | 0 | 0 | 22 | 3 | 0 | 1 | 0 |
| Save the City | 7 | 0 | 0 | 16 | 2 | 2 | 1 | 0 |
| I Hate Rabbits | 12 | 0 | 0 | 16 | 3 | 0 | 1 | 0 |
| Dark Blue | 17 | 1 | 0 | 20 | 4 | 1 | 0 | 0 |
| The Three Hearts | 12 | 1 | 0 | 18 | 1 | 0 | 0 | 0 |
| Crazy Snake | 24 | 2 | 0 | 31 | 1 | 2 | 0 | 0 |
| `lib/` | 3 | 0 | 0 | 6 | 1 | 17 | 3 | 0 |

The state variables of the originals and what became of them are in
[state.md](state.md): 45 that control the flow in the JavaScript, 3 left
in the port (the flags of the sprites of Phaser are data of the engine), each with what would remove it.

## C left

Each piece of C names its class (section 6 of `PORTS.md`) in a comment.

| File | Lines | Class | What |
|------|------:|-------|------|
| `lib/physics.atm` | 85 (a prelude of 68, a block of 10, 7 expressions) | numeric fidelity | the transform of Pixi in 32-bit floats (scale, corners, bounds of a rotated sprite): with doubles, three runs collide differently at an edge |

The bindings of raylib are in env-ray, not in the port. A function of the
prelude that nothing called (an older `phs_bounds`) was removed on
2026-12-17.

## Defects of the originals

Fixed in the port, and in the local copy of the original that the checks
run (`tools/original/fixes/`); details in [relaxed.md](relaxed.md).

| Game | Defect | In Atmos |
|------|--------|----------|
| Princess Quest | `update_heart(h)`: the parameter hides the height `h`, `camera.y + h` becomes a string, and no heart ever dies | impossible as written: `+` of a number and a string is an error, not a concatenation |
| Princess Quest | an empty pool of platforms gives nothing, the next line reads its body, and the exception freezes the game | possible: a spawn into a full pool gives `nil` with no error (a trap of `PORTS.md`); the port tests it |
| The Three Hearts | `this.sound`, a field never set, is read in place of the global `sound`: the sound of the death never plays | possible: a missing field reads `nil`; the port reads the global |
