# Crazy Snake: the death of the snake

General review of 2026-12-18 (`PORTS.md` section 0; rule 3A suspended).

Before: the task `Death` set its field `pub.dead` (false, then true), and
the trace read `death.dead`. After: two labels, and the trace asks
`death ?? ::over::`.

## Transitions

| from | event | to |
|---|---|---|
| alive | `:die` (the update, a wall, the camera) or a move onto itself (the timer) | over |
| over | the tween of the level ends, then `:state` | Death ends, and Play with it |

## Skeleton

```
task Death () {
    ::alive::
    par :any {
        await Every(200, \{ if move_snake() { emit @:parent :die } })
    } with {
        await :die
    }
    ::over::
    ...the sound, the tween of the level...
    await :state
}
```
