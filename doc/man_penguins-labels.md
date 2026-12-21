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

## The task Player (atmos-review, the author, 2026-12-21, "3A")

"A task Player holds everything about the man: body and sprite, moves,
the jump (::boost::/::free::), death and respawn. Play keeps the world
(penguins, coin, labels, update) and sends Player orders as events."
Proposal, for review before the code (rule 3A).

Events between them, in the order of the update of the original:

| who | event | when |
|---|---|---|
| Play -> Player | `:stomp` | a jump on a penguin (overlap) |
| Play -> Player | `:die` | a penguin hits the man, or he leaves the world |
| Play -> Player | `:move` | the arrows, at their place in the update |
| Play -> Player | `:jump` | the jump, after the arrows (as today) |
| Player -> Play | `:died` (`emit @pub`) | the man died: Play updates the best score, kills the penguins, shakes |

Transitions of the life (new); the jump keeps the table above:

| from | event | to |
|---|---|---|
| `::alive::` | `:move` | `::alive::` (LEFT, RIGHT or stop, by the keys) |
| `::alive::` | `:stomp` | `::alive::` (vy -150; the jump boosts from 5) |
| `::alive::` | `:die` | `::dead::` (sound, `alive` false, the fall and the spin, then `:died`) |
| `::dead::` | `:move` | `::dead::` (stop, frame 0) |
| `::dead::` | `:die` | `::dead::` (ignored: `if player.alive` of today) |
| `::dead::` | the fall ends (500 ms) | `::alive::` (at the middle, `alive` true) |

`player.alive` stays a field of the sprite, written by Player: the
physics, the overlaps of Play and the trace read it.

Skeleton:

```
task Player (st) {                      ;; st: the table of the trace
    ...                                 ;; the body, the sprite, the walk
    set pub = [ s=player, b=pbody ]

    ;; the jump: as today, jump_count is st.jump
    spawn {
        loop {
            ::air::
            watching :stomp {
                loop {
                    ::boost::
                    loop on :jump { ... }
                    ::free::
                    await :jump until ...
                    ...
                }
            }
            set st.jump = 5
        }
    }
    spawn {
        loop on :stomp { set pbody.vy = -150 }
    }

    ;; the life
    loop {
        ::alive::
        watching :die {
            loop on :move { ... }       ;; LEFT, RIGHT, else stop
        }
        ::dead::
        eng.play(SND.dead, 0.1)
        set player.alive = false
        pin fall = spawn Fall(player)   ;; the same tweens, in the same order
        spawn motion.Motion(player, &[angle=360], 500)
        emit @pub :died
        watching fall {
            loop on :move { ... }       ;; stop, frame 0
        }
    }
}

task Play () {
    pin st = [ score=0, best=0, jump=1 ]
    pin man = spawn Player(st)
    ...                                 ;; the world, as today
    spawn {
        loop on @man :died { ... }      ;; best, score 0, the penguins, shake
    }
    loop on :update {
        ...                             ;; collisions, overlaps:
        emit @man :stomp                ;;  a jump on a penguin
        emit @man :die                  ;;  a hit
        ...
        emit :move
        emit :jump
        emit :enemy_time
        if <out of the world> { emit @man :die }
    }
}
```

Points to check in the code: the order of the tweens (the fall and the
spin before the label of the best score and the shake, as today); `:died`
is emitted after the spawns of the tweens, and Play reacts in the same
reaction, before the update goes on.
