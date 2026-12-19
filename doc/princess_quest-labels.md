# Princess Quest: on foot and in flight

General review of 2026-12-18 (`PORTS.md` section 0; rule 3A suspended).

Before: a variable `took_heart` repeated the phase of flight for the
trace, and two local flags (`took`, `hurt`) said what the collisions
found. After: the task of her life (`life`) has the labels `::foot::` and
`::flight::`; the trace asks `life ?? ::flight::`; `collisions()` and the
spikes give their lists, and the code tests that they are not empty.

## Transitions

| from | event | to |
|---|---|---|
| foot | `:collide` with a heart | flight |
| foot | `:collide` with a spike (she is hurt) | the end of the life: she only falls |
| flight | `:flown` with `vy > -200` | foot |

## Skeleton

```
pin life = spawn {
    par :any {
        loop {
            ::foot::
            until !(loop on :collide {
                if collisions() { break true }      ;; a heart
                ...spikes...; if #hit > 0 { break false }
            })
            ::flight::
            par :any {
                loop on :collide { collisions() }
            } with {
                await :flown -> filter \{ pb.vy > -200 }
            }
            set emitter.on = false
        }
    } with {
        loop on :move { ...the keys... }
    }
    loop on :move { set princess.frame = 1 }
}
```
