# Keys: from polling to transitions

The author, 2026-12-21: "sobre cursor_down(keys,...) pq nao usar
transicoes? watching :key.up [...] {". Rule 3A: the tables and the
skeletons first; the code waits for the review.

Today 31 uses of `game.cursor_down(keys, k)` in 13 files: a level read in
an update ("is UP down now, pressed since the screen began?").
env-ray gives the edges, `:key.dn` and `:key.up` (`[key=:Arrow.Up, ...]`),
emitted before the `:frame` of the same raylib frame.

## 0. Fidelity

1. Same frame: an edge comes before the update of its frame, so a state
   entered on `:key.dn` is the state of that update, as the poll sees it.
   A press and a release in one frame: no update in the held state, as the
   poll (down false at the update).
2. `born` (Cursor): a task sees only the edges after it starts, so a key
   held from the screen before is not "held" until pressed again: the rule
   of `Cursor` comes for free, and `Cursor`/`cursor_down` go away where all
   uses become transitions.
3. A screen ends in an update (Phaser starts the next state there): after
   the key edge, an `await :update` keeps the end in the same frame.

## K1. Press to leave a screen

Files: man_penguins/menu, pixel_war/intro, dark_blue/menu, dark_blue/end
(after `time`), princess_quest/menu and dead (or the pointer), run/play
(the label of the arrows fades at the first UP).

| from | event | to |
|---|---|---|
| (start) | `:key.dn` UP | (end, at the update) |

```
await :key.dn &[key=:Arrow.Up]
await :update
```

dark_blue/end: the press counts after `time` and while held:

```
await time
...                         ;; K2, with the wait done
```

## K2. Held at a moment (Over of pixel_war and of run)

`await Wait(800)`, then UP down (pressed during the wait and still held,
or pressed later).

| from | event | to |
|---|---|---|
| ::up:: | `:key.dn` UP | ::held:: |
| ::held:: | `:key.up` UP | ::up:: |
| ::held:: | the wait done | (end) |

```
val wait = spawn game.Wait(800)
loop {
    ::up::
    await :key.dn &[key=:Arrow.Up]
    ::held::
    watching :key.up &[key=:Arrow.Up] {
        await wait
        ...                     ;; escape: the end
    }
}
await :update
```

## K3. Repeat while held

pixel_war/play (fire every 300 ms), box_jump/play (jump whenever on the
ground).

| from | event | to |
|---|---|---|
| ::up:: | `:key.dn` UP | ::held:: |
| ::held:: | `:key.up` UP | ::up:: |
| ::held:: | 300 ms / on the ground | ::held:: (fire / jump) |

```
loop {
    ::up::
    await :key.dn &[key=:Arrow.Up]
    ::held::
    watching :key.up &[key=:Arrow.Up] {
        loop {
            fire()
            await game.Wait(300)
        }
    }
}
```

box_jump: the body of `::held::` is
`loop { await :update until body.touching.down ; jump() }`, inside the
`loop on :update` of the play (the order of the update: to see in the code).

## K4. Jump with a boost while held (man_penguins, dark_blue)

man_penguins/play today: `::boost::` polls UP, `::free::` awaits UP down
and on the ground.

| from | event | to |
|---|---|---|
| ::free:: | `:key.dn` UP | ::ready:: |
| ::ready:: | `:key.up` UP | ::free:: |
| ::ready:: | `:jump`, on the ground | ::boost:: (jump sound, vy) |
| ::boost:: | `:jump`, count < 20 | ::boost:: (vy) |
| ::boost:: | count = 20 | ::ready:: (count 0) |
| ::boost:: | `:key.up` UP | ::free:: (count 0) |
| (any) | `:stomp` | ::boost:: (count 5) |

```
loop {
    ::free::
    await :key.dn &[key=:Arrow.Up]
    watching :key.up &[key=:Arrow.Up] {
        loop {
            ::ready::
            await :jump until pbody.touching.down
            ...                     ;; sound, count 1, vy
            ::boost::
            loop on :jump {
                until jump_count >= 20
                ...                 ;; count + 1, vy
            }
            set jump_count = 0
        }
    }
    set jump_count = 0
}
```

As today, a jump starts again when UP is still held and the man lands.
`:stomp` stays a `watching` around it all, as today.

dark_blue/play is the same machine, with 12 and the counts of the trace.

## K5. Direction levels, with priority

man_penguins, pixel_war, dark_blue, princess_quest (with the halves of the
pointer): LEFT before RIGHT; run: LEFT, RIGHT, UP, DOWN.

The poll reads the set of keys held; as transitions, one state per set:

| from | event | to |
|---|---|---|
| ::idle:: | dn L | ::left:: |
| ::idle:: | dn R | ::right:: |
| ::left:: | up L | ::idle:: or ::right:: (R held?) |
| ::left:: | dn R | ::left:: (L first) |
| ::right:: | dn L | ::left:: |
| ::right:: | up R | ::idle:: |

`up L` with R held needs `::both::`, or a poll of R at the edge; run has
4 keys: 16 sets. Each state runs the update of today (`loop on :update`,
velocity and animation).

```
loop {
    ::idle::
    watching :key.dn until (it.key == :Arrow.Left) || (it.key == :Arrow.Right) {
        loop on :update { ... }         ;; stop
    }
    ...                                 ;; to ::left:: or ::right::, by it.key
}
```

## Questions

1. K1–K4 as transitions?
   A. yes (recommended: one key, few states, `born` for free).
   B. no.
2. K5 (several keys, priority)?
   A. keep the poll of the level, which is what the original does
      (recommended: the table grows with the sets of keys).
   B. transitions with `::both::` (2 keys) and, for run, the poll.
   C. transitions everywhere.

## Decisions and the code (the author, 2026-12-21: "7A 8A")

1. K1 and K2: as above (`await :key.dn`, `watching :key.up`). Princess
   Quest: the key or the pointer, `<:key.dn [...] || :mouse.button.dn
   [...]>`; its menu runs the update in a `par :any` until the press and
   the update of its frame.
2. K3, Pixel War: as above, with the end of the 300 ms in a `var time`,
   so that a release and a new press do not fire before it.
3. K3, Box Jump, and K4 (Man vs Penguins, Dark Blue): the poll stays.
   The key meets other state in the update (the ground; the boost of a
   stomp, with UP up; the jumps of Dark Blue, muted during Next), so the
   machine reads the level of UP where it tests the rest. A task of the
   transitions of the key read by its label (`game.Key`, 919868c) only
   renamed the poll; the author: "nao faz sentido tratar up de forma
   especial. o query de teclas ja estava bom antes" (2026-12-21).
4. K5: the poll stays (`Cursor`, `cursor_down`).
