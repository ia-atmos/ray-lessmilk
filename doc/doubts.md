# Doubts of the general review (2026-12-18)

The general review of the author (PORTS.md section 0; rule 3A suspended):
each doubt decided on the conservative side (the change that keeps the
behavior), and the work went on. The author reads them at the end.

| # | What | Options | Chosen | Why |
|---|------|---------|--------|-----|
| 1 | The rule "the skeleton before the code" in this repo's `CLAUDE.md` (asked to the author on 2026-12-18; auto mode had blocked the edit) | A. add it to `CLAUDE.md`; B. no change, the rule lives in `PORTS.md` section 0 of lang | A | the author answered "1" (2026-12-19) |
| 2 | The flags of the sprites of the emulated Phaser (`alive`, `exists`, `visible`, `emitter.on`), and the awaits that poll them (`await :update -> filter \{ !s.exists }`: a thing, a penguin, a coin ends when its sprite no longer exists) | A. events at the sprite as a place (`emit @s :killed` from `sprite_kill` and the kill out of the world, `await @s :killed`); B. keep them as data of the engine, polled once per update | B | the engine reads them as Phaser did (physics, drawing, groups); an event would wake the task inside the kill, earlier than the poll at the next update, and change the order of the traces |
| 3 | Connected: `count`, `kind` (-1 until the first dot of a move) and `pos_i`, `pos_j`, the chain of the move | A. a record per move, declared inside the loop of the moves; B. keep the variables of the original | B | they are data that the trace prints (`kind` -1 too), reset at the end of each move as the original |
| 4 | Pixel War: `evolution` selects one, two or three fires | A. a phase per level of power; B. keep it as data | B | it is a level that goes up and down with the game (a hit, an evolution), printed in the trace: data, not a phase of the code |
| 5 | Box Jump: `rotation` keeps the last rotation, set to nil once it is paused | A. mute it each time, with no nil; B. keep | B | muting an ended rotation again was not checked against the traces; the nil is the "paused once" of the original |
| 6 | Dark Blue: the jump counter `st.jump`, read in the `until` of its own task | A. labels `::ground::`/`::jumping::` as in Man vs Penguins; B. keep | B | no order from outside (no stomp): the counter is data of its own task, printed by the trace |
| 7 | Local flags of a pass (`hit` in Fill the Holes and Crazy Snake, `taken`, `again`, `over`) | A. rewrite each as a nesting; B. keep | B | each is the result of a loop over a list in one reaction, not a phase that lasts |
| 8 | `step-on-clock` (IDIOMS, SHOULD): the engine steps the emulated Phaser on `loop on :frame` (`lib/game.atm`) | A. `loop dt on :clock`; B. keep `:frame` | B | the traces are per frame, and the elapsed time of each step comes from the clock of the engine, as Phaser's; a step on `:clock` would change when the steps happen |
| 9 | `tag-via-format` (SHOULD): the traces print the screen with `to.string(screen(), true)` | A. `to.stringf("%s", ...)`; B. keep | B | the text of the traces must stay the same, byte for byte; not checked that the two give the same text |
| 10 | `library-clamp-random` (SHOULD) names `sign` in Fill the Holes' menu | A. rename; B. keep | B | it is not a sign of a number but the `sign` of the original (a side of a line, for `in_triangle`) |
| 11 | Language: `emit @:parent :over` from `Next`, a task in a pool of Play, does not reach Play (the idiom `emit-target` says to name `@:parent`); `emit @2` did | A. `emit @pub :over` in Next and `await :any @tweens :over` in Play; B. `emit @:global` | A | the event is at its place, seen only by who awaits it there; checked by hand on Endd (not in the runs), the same trace. Sent to atmos |
| 12 | Language: `await :any @tweens :over` as the last statement of a branch of `par :any` stops at run time, `invalid escape : pool pinned` (it gives the task, which is the value of the branch) | A. a `nil` after it; B. `val _, _ = await ...` | A | `no-unused-val` says not to write `val _ =`. Sent to atmos |
