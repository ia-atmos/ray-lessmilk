# Man vs Penguins: the jump

General review of 2026-12-18 (`PORTS.md` section 0; rule 3A suspended),
then the author (2026-12-20 and 2026-12-21, via atmos-review).

Before: the jump task awaited `:jump` with a filter that read
`jump_count != 0`, and the overlap with a penguin wrote `jump_count = 5`
from the update (an order kept in the counter, polled by the next
`:jump`). After: the overlap emits `:stomp`, a `watching :stomp` holds
the two phases of the jump, named after what the player sees, and the
counter is only data (the count of the original, for the trace).

1. `::boost::`: rising with the impulse, UP held, up to 20 updates.
2. `::free::`: no impulse, still rising or falling, until it touches the
   ground with UP.

## Transitions

| from | event | to |
|---|---|---|
| boost (at the start: count 1) | `:jump`, UP held, count < 20 | boost, count + 1 |
| boost | `:jump`, UP released or count 20 | free (count 0) |
| free | `:jump`, UP on the ground | boost (a new jump: the sound, count 1) |
| boost or free | `:stomp` | boost, count 5 (it steps at the `:jump` of the same update) |

## Skeleton

```
spawn {
    loop {
        ::air::
        watching :stomp {
            loop {
                ::boost::
                loop on :jump {
                    until (!UP || (jump_count >= 20))
                    set jump_count += 1
                    set pbody.vy = -200
                }
                set jump_count = 0
                ::free::
                await :jump until (UP && on the ground)
                eng.play(SND_JUMP, 0.08)        ;; a new jump
                set jump_count = 1
                set pbody.vy = -200
            }
        }
        set jump_count = 5
    }
}
```

## The case of a restart inside the boost

The function `step` of before, as the original, started a new jump (the
sound, count 1) when UP was held on the ground in the middle of a jump.
In the boost the man rises (vy -200 set at each `:jump`, after the
collisions of the update), so he cannot touch the ground there; the only
candidate was the first update of the game, which starts in a jump at
count 1, but the man starts in the air (at the middle of the screen,
falling), so it does not touch the ground either. No fix was needed: the
traces are the same, plain and ASAN.
