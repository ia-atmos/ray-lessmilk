# Man vs Penguins: the jump

General review of 2026-12-18 (`PORTS.md` section 0; rule 3A suspended).

Before: the jump task awaited `:jump` with a filter that read
`jump_count != 0`, and the overlap with a penguin wrote `jump_count = 5`
from the update (an order kept in the counter, polled by the next
`:jump`). After: the overlap emits `:stomp`; the task has the labels
`::jumping::` and `::ground::`, and the counter is only data (the count
of the original, for the trace).

## Transitions

| from | event | to |
|---|---|---|
| jumping (at the start: count 1) | `:jump`, UP held, count < 20 (or on the ground with UP: count 1) | jumping |
| jumping | `:jump`, UP released or count 20 | ground (count 0) |
| jumping | `:stomp` | jumping, count 5 |
| ground | `:jump`, UP on the ground | jumping (the step at once, count 1) |
| ground | `:stomp` | jumping, count 5 (the step at the `:jump` of the same update) |

## Skeleton

The author (2026-12-20, via atmos-review): one `watching :stomp` around
both phases, and the one `set jump_count = 5` right after it, in place of
a `par :any` per phase that each reacted to `:stomp`.

```
spawn {
    loop {
        ::air::
        watching :stomp {
            loop {
                ::jumping::
                loop on :jump { until !step() }
                set jump_count = 0
                ::ground::
                await :jump until (UP && on the ground)
                step()
            }
        }
        set jump_count = 5
    }
}
```

A stomp in `::jumping::` or `::ground::` aborts the phase, sets 5, and
enters `::jumping::` again, whose `loop on :jump` steps at the `:jump` of
the same update (it comes after the overlap). The traces are the same.
