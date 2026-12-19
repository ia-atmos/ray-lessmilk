# The screens of each game: labels, not `G.screen`

General review of 2026-12-18 (`PORTS.md` section 0; rule 3A suspended).

Before: the main block of each game set `G.screen` before each screen
(`set G.screen = :Play` then `await Play()`), and the trace read it. The
field repeated where the code was.

After: a task `Screens` in `main.atm` whose labels are the screens; the
trace asks it (`G.screens ?? ::play::`) through `screen()` of
`common.atm`, which gives the name the trace prints.

## Transitions

| from | event | to |
|---|---|---|
| menu (intro) | the menu ends | play |
| play | the play ends (the game is over) | end (over, dead) |
| end | the end screen ends | play |

Box Jump and Run! start at play; Box Jump, Fill the Holes, Man vs
Penguins and The Three Hearts have no turn back; Save the City has one
screen only (no labels).

## Skeleton

```
task Screens () {
    ::menu:: await Menu()
    loop {
        ::play:: await Play()
        ::end::  await End()
    }
}
pin screens = spawn Screens()       ;; after the Tracer, as before
set :out G.screens = screens
await screens
```

```
func screen () {                    ;; common.atm: the name in the trace
    ifs {
        G.screens ?? ::play:: => :Play
        G.screens ?? ::end::  => :End
        else => :Menu
    }
}
```

The label is crossed where `set G.screen` was, in the same reaction, so
the trace is the same.
