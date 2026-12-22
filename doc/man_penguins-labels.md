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

## Player, Penguin and Sprite as tasks (the author, 2026-12-21)

Decisions: 3A (a task Player), and on top of it, through atmos-review,
"2. Fall becomes the dying phase of Player [...] player.alive goes",
"3. the same for Flatten: flattening is the last phase of Penguin [...]
e.alive, the pool e.tw and enemy_die's spawn of Flatten go; the death of
all penguins becomes an order (event) at them"; here, "sprites: pq nao
tasks?" (pingus gui.atm) and "8A": all together, Man vs Penguins first.
Reviewed (the author, 2026-12-21, "6A 7A"), and written in
games/man_penguins/play.atm; the notes of the code are at the end.

### Sprite and Text (lib/sprite.atm)

A sprite is a task whose `pub` is the record of today: the body, Play and
the trace read `t.x`, `t.frame`... as now. It draws itself and animates
itself; it lasts while its task lasts.

```
task Sprite (img, x, y) {
    set pub = :Sprite [ ... ]           ;; the record of today
    par {
        loop on :pre  { sprite_update(pub) }
    } with {
        loop on :draw { sprite_draw(pub) }  ;; if visible
    }
}
task Text (x, y, s, size, align, font)  ;; the same, with text_draw
```

The order of drawing is the order of the tasks in the tree: in Play, the
order of creation, which is the display list of Phaser (player, penguins,
coin, labels, platforms, walls). The clear of the screen is the first
task of Play.

### Events

| who | event | when |
|---|---|---|
| Play -> man | `:stomp` | a jump on a penguin |
| Play -> man | `:die` | a penguin hits him, or he leaves the world |
| Play -> man | `:move`, `:jump` | the arrows, the jump, at their places in the update (as today) |
| man -> Play | `:died` (`emit @pub`) | Play: best score, score 0, the penguins die, shake |
| Play -> a penguin | `:die` (`emit @t`) | a stomp on it |
| Play -> the penguins | `:die` (`emit @enemies`) | the man died |
| Play -> a penguin | `:lost` (`emit @t`) | it fell below the screen (a new one comes) |

### Player

| from | event | to |
|---|---|---|
| `::alive::` | `:move` | `::alive::` (LEFT, RIGHT or stop) |
| `::alive::` | `:stomp` | `::alive::` (vy -150; the jump boosts from 5) |
| `::alive::` | `:die` | `::dying::` (sound, the fall and the spin, `:died`) |
| `::dying::` | `:move` | `::dying::` (stop, frame 0) |
| `::dying::` | `:die` | `::dying::` (ignored) |
| `::dying::` | the fall ends (500 ms) | `::alive::` (at the middle) |

The jump keeps its table (`::air::`, `::boost::`, `::free::`), in a task
of its own inside Player, with `st.jump`.

```
task Player (st) {
    pin spr = spawn sprite.Sprite(IMG.player, W/2, H/2)
    val b = physics.Body(spr, :player, pub)     ;; (*) the body knows its task
    set pub = [ s=spr, b=b ]
    spawn {                                     ;; the jump, as today
        loop {
            ::air::
            watching :stomp {
                loop {
                    ::boost::
                    ...
                    ::free::
                    ...
                }
            }
            set st.jump = 5
        }
    }
    loop {
        ::alive::
        watching :die {
            par {
                loop on :move { ... }           ;; LEFT, RIGHT, else stop
            } with {
                loop on :stomp { set b.vy = -150 }
            }
        }
        ::dying::
        eng.play(SND.dead, 0.1)
        pin fall = spawn motion.Motion(spr, &[y=H+10], 500)
        spawn motion.Motion(spr, &[angle=360], 500)
        emit @pub :died                         ;; after the tweens, as today
        watching fall {
            loop on :move { ... }               ;; stop, frame 0
        }
        set spr.x, spr.y = (W/2, H/2)
    }
}
```

### Penguin

| from | event | to |
|---|---|---|
| `::alive::` | `:update`, it no longer exists (out of the world) | (end) |
| `::alive::` | `:die` | `::flat::` (the tween of sy, 150 ms) |
| `::alive::` | `:lost` | `::lost::` |
| `::lost::` | it no longer exists | (end) |
| `::flat::` | the tween ends | (end: the death) |

```
task Penguin (sx) {
    pin spr = spawn sprite.Sprite(IMG.enemy, W/2, 0)
    val b = physics.Body(spr, :enemy, pub)
    set pub = [ s=spr, b=b ]
    defer { physics.body_remove(b) }
    ...                                         ;; anchor, gravity, walk
    ::alive::
    val ended, e = watching <:die || :lost> {
        await :update while spr.exists          ;; out of the world: the end
    }
    if !ended {
        match e {
            :die => {
                ::flat::
                await motion.Motion(spr, &[sy=0], 150)
            }
            :lost => {
                ::lost::
                await :update while spr.exists
            }
        }
    }
}
```

### Play

```
task Play () {
    spawn { loop on :draw { ray.clear(BG) } }  ;; first: under all
    pin st = [ score=0, best=0, jump=1 ]
    pin man = spawn Player(st)
    pin enemies = tasks(40, \(new, old) { new.slot < old.slot })
    pin coin = spawn sprite.Sprite(IMG.coin, 150, H/2)
    pin label = [ score = spawn sprite.Text(...), best = ..., tuto = ... ]
    pin platforms = Bricks(PLATFORMS, :platform)   ;; a pool of Sprite tasks
    pin walls     = Bricks(WALLS, :wall)
    spawn {
        loop on @man :died {
            ...                                 ;; best, score 0, shake
            emit @enemies :die
        }
    }
    loop on :update {
        ...                                     ;; collisions
        ;; a jump on a penguin: t is the task of the body
        if <from above> && (t ?? ::alive::) && (man ?? ::alive::) {
            emit @t :die ; eng.play(SND.kill) ; shake(2, 80) ; emit @:global :kill
            emit @man :stomp
        } else {
            emit @man :die
        }
        ...
        emit :move
        emit :jump
        ...
    }
}
```

### (*) The physics and the life of a body

Today the physics reads `sprite.alive` (lib/physics.atm:329: a dead body
does not collide: the man falls through the floor, a flat penguin does
not hit him). With the field gone, the body asks its task:

- A. `Body(spr, group, task)`, and a body is live while
  `task ?? ::alive::` (a body with no task, a brick or the coin, is always
  live): a convention of the label, read by lib/physics.atm (recommended).
- B. keep a field of the body, written at the transitions (`set b.dead =
  true` at `::dying::`): the flag that the decision takes away.

The trace reads `man ?? ::alive::` and, for each penguin,
`t ?? ::alive::`.

### Points to check in the code

1. The order of the tweens: the fall, the spin, the label of the best
   score, the penguins (`emit @enemies :die`, in the order of the pool),
   the shake, as today.
2. The end of a flat penguin: today its task ends at the next `:update`
   after the tween; as a phase, at the end of the tween; `#enemies` may
   change earlier (the trace tells).
3. The draw: the suite compares traces, not the images of the games: the
   screenshots (RL_SHOT) before and after, compared by hand.

### The code (2026-12-21)

1. The records keep their constructors, renamed `sprite_new` and
   `text_new` in all the games, so that the tasks take the names `Sprite`
   and `Text`; the other games still draw records, by hand.
2. A task keeps a task in a field with `set :out`: `set :out pub.s = spr`
   (a table with a task in it does not escape to `pub`), and `Body` keeps
   the sprite and the owner the same way (`b.spr`, `b.owner`).
3. `Body(spr, group, owner)`: the body is live while `owner ?? ::alive::`
   (6A); with no owner, as before.
4. The spin of the man is pinned as the fall is, and `::dying::` ends at
   `watching <fall && spin>`: an unpinned spin would be aborted with the
   step of the loop, before its last step.
5. Bricks is a task with a pool of Sprite tasks; the group vector and
   `group_draw` are gone from the game.
6. The points to check: the traces of both runs are the same; the
   screenshots of both runs, every 30 frames (278), are the same, byte for
   byte; a penguin that left the world never gets `:die` from the death of
   the man, since the tasks of the pool awake on `:update` before Play.
7. The pool of the penguins is in the order of the slots of the group of
   the original (2026-12-22, lang c2dcd5f7): a new penguin takes the first
   free slot, as getFirstExists(false), and its place in the pool.
