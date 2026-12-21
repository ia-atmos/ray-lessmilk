# TODO

Everything that is pending in the session that ports the Lessmilk games
(`ia-atmos/ray-lessmilk`): asked and not decided, reported and not
acknowledged, or known and not done. Keep it current: remove an item when
it is settled, add one whenever something is left open, in the same commit
when possible.

The numbers do not change. Numbers that are missing were settled (see the
end).

Last update: 2026-12-16.

## A. Decisions waiting for an answer

Each has the option recommended by this session.

| # | Decision | Recommended |
|---|----------|-------------|
| 4 | The harness sends no key repeat: a key held from one state into the next stays up in Phaser until pressed again; in a browser the keyboard would send it again after about half a second | Keep it so (deterministic, and the same in the port, `Cursor`/`key_down`); it is written in `doc/fidelity.md` |

## B. Work known and not done

| # | Work |
|---|------|
| 22 | Dark Blue: no run gets through the fourth level of `levels.atm` (`s.level` 4), so levels 4 and 5 and Endd are not compared. Tried 2026-11-22: the bot (`tools/original/bot/10.js`) reaches it in 4989 frames and then stays at the start (25000 frames): the coins are to the left, beyond a wall 3 tiles high and a red pit, and it pushes against the wall; varying its take-off and its timing after deaths (as the bot of Box Jump) did not help. It needs a plan for that level (climb, run left, jump the pit) |
| 24 | The Three Hearts: no run reaches the second and third hearts or the end (the emitter of hearts is not ported). Tried 2026-11-26: in 8000 frames the bot takes one heart and stays at (385.67, 740), pressing into a gap one tile wide: the body is 40 px wide as the tile, and Phaser 2.0.1 does not separate a body on x when it moves only on y, so it passes only at an exact x (380), which steps of 230/60 px never reach (the bot overshoots, 381.83 and 378.00). It needs a route by wider passages, or a way to align against a wall first |
| 18 | `skip` of the compiler: where a game emulates a `continue`, use it in the relaxed version (see 15) |
| 13 | Consider `await(n, :e)` of the compiler (the nth occurrence of a pattern) where a port counts frames |
| 15 | The relaxed ports (`doc/relaxed.md`): merged into main on 2026-11-26; what is left: the control that is behaviour stays, as the slots of Pixel War and Fill the Holes |
| 33 | Coverage, 2026-12-16 (state variables removed): no stored run restarts a level of Fill the Holes during its end (`Ending`), opens the tutorial of Connected (checked by screenshots, by hand), or reaches Endd of Dark Blue (checked by hand with the last level set to 3; see 22) |
| 34 | The mouse buttons of env-ray are numbers (`e.button == 0`, in `lib/game.atm` and `lib/input.atm`): an encoding of the library in the event. Ask env-ray for a tag (`:left`) |
| 35 | Tables per frame left after the review of 2026-12-16: `eng_lines` splits each text drawn char by char, and `overlap6` makes a box per body for the quadtree (Dark Blue). Small; to measure before changing |

## C. Reported or decided, and not acknowledged by the author

None (the eight that were here are in Settled, 2026-11-22).

## D. Older items

None.

## Items (#N)

The standing rule of the author (2026-11-18): everything put to him has a
number `#N`, unique in this session, in order, never reused; from another
session `session#N` (this one is `ray-lessmilk`). The numbers in the
tables above were given before the rule and stay as they are.

| # | Item | Kind | State |
|---|------|------|-------|
| #1 | What comes next: the new vocabulary of `ray.atm` (TODO 27, traces kept identical), or the relaxed ports on top of the tag `exact` (TODO 15) | decision | the vocabulary done by the session (to be confirmed); the relaxed ports next |
| #2 | Go back to the first form of three rewrites of the first migration of `pin` (the cache of images and sounds, `sprite_add`, the text of a letter of Save the City), which the rules allow again | decision | merged into main (2026-11-22, the author: "follow your recommendations") |
| #3 | `set :out` (compiler 8361f88): a place outside refers to a value pinned inside, until the block ends. Use it for the global lists that refer to what a screen owns: the bodies would refer to the sprites of the screen (no `Body(do { ... })`, no ownership by the list), the tweens would keep their object (no mark and emit per tween), the trace could read the screen (no `:trace` hooks). To try on a branch, keeping the traces | decision | merged into main (2026-11-22, the author: "follow your recommendations"); 33 tests identical on compiler 98e4787 |
| #4 | Answer to the general instruction for the ports (2026-11-26, pico-1oom#29 through `atmos`): how much the port follows it, what to redo, a grade | answer | given in this session (grade 5): the exact ports follow fidelity as frame-exact traces, which carried Phaser's internals (32-bit floats, quadtree, recycled slots) and some bugs of JavaScript; the relaxed ports (TODO 15) are where 1-4 apply |
| #5 | Excerpt, idiomatic: a timer as a loop that awaits (`games/run/play.atm:75-83`) | excerpt | shown |
| #6 | Excerpt, bad: an emulated bug of JavaScript, a shadowed `h` compared with a string, which kills no heart (`games/princess_quest/play.atm:229-230`) | excerpt | shown; to fix in the relaxed port (instruction, item 4) |
| #7 | Excerpt, idiomatic: a rabbit as a task that owns its sprite, body and tweens (`games/i_hate_rabbits/play.atm:16-32`) | excerpt | shown |
| #8 | Excerpt, bad: `set pub = [ s=r ]` then `set :out pub.tw = tw` to show the pool of a task (`games/i_hate_rabbits/play.atm:20-21`) | excerpt | shown |
| #9 | Excerpt, idiomatic: the hearts below the screen die, the bug of the original fixed (`games/princess_quest/play.atm:236-245`) | excerpt | shown |
| #10 | Excerpt, bad: Pixel War keeps the slots of its groups, because a quirk of Phaser (where a sprite died) decides which spawns vanish (`games/pixel_war/play.atm:34-42`) | excerpt | shown |
| #11 | Excerpt, idiomatic: a penguin as a task, its life in one place (`games/man_penguins/play.atm:179-205`) | excerpt | shown |
| #12 | Excerpt, bad: `thing` and `living`, helpers that redo a group of Phaser over a pool (a capacity, the sprites that exist) (`games/princess_quest/play.atm:57-74`) | excerpt | shown |
| #13 | Excerpt, idiomatic: the effects of Crazy Snake as a table by score, walked by a task that awaits each (`games/crazy_snake/play.atm:156-178`, `207-211`) | excerpt | shown |
| #14 | Excerpt, bad: the same task must be the last branch of the `par`, after the update, to see the score of the coin of that update: an order of waking that nothing in the code says (`games/crazy_snake/play.atm:203-217`) | excerpt | shown |
| #15 | Merge the branch `relaxed` into main (the exact ports stay at the tag `exact`; the expected traces of Connected and Princess Quest change with it) | decision | merged into main (2026-11-26, the author: "ok") |
| #16 | Excerpt, idiomatic: a coin of Dark Blue as a task, which ends when its sprite no longer exists (`games/dark_blue/play.atm:73-81`) | excerpt | shown |
| #17 | Excerpt, bad: `set :out s.tw = tw`, the sprite pointing at the pool of tweens of its own task, so that `take_coin`, which gets a body, can reach it (`games/dark_blue/play.atm:79`) | excerpt | shown |
| #18 | Excerpt, idiomatic: an index by a name without parentheses, `ENG_IMAGES[path]` (`lib/engine.atm:364`), one of the 32 of the rewrite of `@(name)` | excerpt | shown |
| #19 | Excerpt, bad: `[.[k]=i]`, a key computed in a table constructor, keeps its parentheses, as the only way to build a table whose key is in a variable (`games/man_penguins/play.atm:49-51`) | excerpt | shown |
| #20 | State variables that stay (doc/state.md), asked one at a time: (1) `alive` of the sprites and `emitter.on`, flags of the emulated Phaser; then the jump counters (Man vs Penguins, Dark Blue), `took_heart` (Princess Quest), `jump`/`entering` (I Hate Rabbits), `e.dir` (Dark Blue) | decision | (1) the author (2026-12-17): structured code, the flag kept only for the queries of the engine and the trace ("1"): done in Box Jump, The Three Hearts, Dark Blue, Princess Quest; (2) the jump counters as tasks, the count kept for the trace (the author, 2026-12-17: "A"): done; (3) `took_heart` as a phase, by the same form (2026-12-17); (4) `jump`/`entering` of I Hate Rabbits: SPACE as an event in the order of the pool (the author, 2026-12-17: "A"): done |

## Settled

- 31, 32 (2026-12-16, the review against PORTS.md asked by the author
  through `atmos`): `doc/table.md` recounted with `tools/count.py`, which
  now leaves out the lines that import (`--imports` counts them);
  `doc/loc.md` has the totals, the mechanisms (`tools/mechanisms.py`), the
  C left by class, and the defects of the originals.

- The include plan, step 1 (2026-12-02, the author: "pode fazer um jogo de
  cada vez?", the plan of atmos-lang): env-ray by the .cfg of each program
  (`games/<game>/main.cfg`, `tst/env/<test>.cfg`), no copy of the
  environment (`env/` gone), no `tools/atmos.sh`, the new command line
  (`atmos --emit=exe:<out> <program>`, `--debug=asan`), compiler lang
  8b7ae90, env-ray 1135b17. `set :out` refers to tasks and pools only: the
  physics of a screen and its trace are small tasks, the tweens a mark and
  `:tween.step` again. The 36 tests pass, plain and with ASAN.
  `tools/play.sh` waits for a build of env-ray for a desktop.
- The include plan, step 2 (2026-12-02): `lib/` as closed modules (a new
  `lib/world.atm` with the shared state, so that the imports have no cycle;
  the C that crosses modules in a `:prelude.h`), then the twelve games a
  game at a time (a `common.atm` per game with its constants and `G`, its
  variables; each file imports by name what it uses and exports what the
  others use). No `include` left; 291 imports. The 36 tests pass, plain and
  with ASAN (lang 8b7ae90, env-ray 1135b17).

- The compiler at ae8ca73 and 95946fe (2026-11-23: the end of a block is no
  longer an event): the 36 tests pass, traces identical.

- The bench again (TODO 30, 2026-11-22, compiler 3ffac71): `doc/bench.md`;
  Dark Blue 4.72 to 1.26 ms of logic, the ports 21 to 39 MB.

- Box Jump (TODO 12, 2026-11-22): `tst/box_jump/win.run`, by a bot that
  learns each level by dying (`tools/original/bot/3.js`): the twenty levels,
  End from frame 14833, 102 deaths; the port gives the trace of the
  original, 15100 frames.

- Princess Quest (TODO 17, 2026-11-22): `tst/princess_quest/spikes.run`, by
  a bot (`tools/original/bot/6.js`): score 305, spikes from frame 1159; the
  port gives the trace of the original, 1550 frames. Found: in a second game
  the original throws (`add_platform_moving` when the pool of platforms is
  empty), which ends a run in the harness.

- Fill the Holes (TODO 16, 2026-11-22): `tst/fill_the_holes/win.run`, the
  fifteen levels solved (levels 7 to 15 by a breadth-first search over the
  rules of the original), then End: the port gives the trace of the
  original, 11293 frames.

- Acknowledged by the author (2026-11-22, "follow your recommendations"):
  - The order of L4 and L5 changed: the games on Phaser 1.1.3 first (I Hate Rabbits, Man vs Penguins, Connected, then Fill the Holes and Princess Quest), the three games on other versions of Phaser last (10, 11, 12)
  - Of the student's documents, only Run! has an analysis; the other READMEs are a TODO of 6 to 9 lines. The documents of the other games are this session's
  - The assets of games 3 to 12 come from the student's port (the copy of the site has only games 1 and 2); compared byte by byte where both exist
  - The easings of `reasings.h` are not used for Motion: they are 32-bit floats, and the traces need the doubles of JavaScript (the formulas are the same)
  - The code that runs is `phaser113.min.js`, whose minifier reordered `updateMotion`; the other formulas were checked against it
  - Text: Liberation Sans and Mono for Arial and Courier (SIL OFL, in `lib/fonts/`); the line height and the width are those of Chromium, a vertical correction of `0.12 * size` was measured on two sizes only
  - A tween whose task is aborted is deleted; Phaser would go on moving the object. No run shows a difference
  - The new rules of `pin` (compiler `98ad03a`, approved by the author on 2026-11-15): the port was migrated with the same traces (26 tests on `3a6ffe9`); bodies own their sprites, the list of tweens holds marks and the pass emits `:tween.step`, the traces of the screens answer `:trace`; `ctl` of `Motion` gone (its `pub.stop`). Report sent to the compiler session; in `doc/compiler.md`

- Connected (TODO 14, 2026-11-22): the move is a sequence (`await` of the
  press, the updates while down, `await Wait(300)`); `clicked` and
  `next_time` gone, control left 0; the two runs give the same traces.
  `doc/table.md` recounted (all rows: the ports changed since).
- The music (TODO 19, 23, 2026-11-22): `eng.music` and the others; Crazy
  Snake and Dark Blue loop it and stop it as the originals, and Crazy Snake
  stops the sound of the death when End restarts.
- The memory (TODO 30, part): a scaled text (`text_draw`, Phaser 1.1.3) is
  drawn at its size under its scale, as Pixi draws its picture, in place of
  at its size times the scale, which loaded a font for each size a tween
  went through: Crazy Snake 196 MB to 35 MB, same traces.

- #2 and #3 merged into main (2026-11-22). The tweens: a `set :out` of
  `obj` (a value of the screen, not of the task) kept an entry until obj
  ended, which the runtime scans at each finalization: Dark Blue spent 34%
  of its instructions there; the task now pins a table (object, start, end,
  control) and the record refers to it. Reported to atmos-lang. The branch
  `exp-screen-context` (28) is closed: #3 keeps its useful part.
- The test mode of raylib (env/raylib.patch): `RL_INPUT` is read on from
  where the last frame stopped (it was read whole each frame: 4% of Dark
  Blue's instructions with the inputs of its bot).

- The compiler at f416c03 (`mute`, `stage`, `solo` keywords: `mute` of
  the menu of Princess Quest became `mute_btn`, also on the branches) and at
  98e4787 (`loop in nil` is an error; the tag of a table in its header):
  the 33 tests pass, traces identical (2026-11-22).

- ASAN on the compiler f999c52 (2026-11-21, asked by atmos-lang: unpinned
  cycles no longer collected, atmos-pin#18): the 33 tests pass, no error and
  no leak of the sanitizer.

- The compiler at 34c381b (2026-11-21, asked by atmos-lang: atmos-pin#17,
  #3): the 33 tests pass, and no error output says `invalid pin : shared`.

- The case study (2026-11-20, TODO 7, by the session, to be confirmed):
  `doc/case-study.md`, six patterns (screens, timers, one-shot awaits,
  entities as tasks, chains of tweens, what a screen owns), from Run! and
  else Save the City and Box Jump, with what did not become simpler.

- The bench (2026-11-20, TODO 6, with the measure asked by paper-games,
  their #4): `doc/bench.md`, from `tools/bench.py`: the frame and the logic
  alone (raster and copy skipped on both sides: `RL_NODRAW` in the patch of
  raylib, `NODRAW` in the harness), CPU time of the process, median of 3,
  ms a frame, with the ratio; the memory of each side. Every measured run
  gives the trace of the original. The launcher: `tools/play.sh`, with
  raylib for a window (`DESKTOP=1 tools/setup.sh`, needs the X11 headers):
  tried under Xvfb (Mesa): Run! opens in a window and plays.

- `set :out` (#3, 2026-11-20, branch `pin-out`, on top of #2; not merged).
  Each screen that has bodies pins `Physics_screen()` (its bodies, the
  quadtree of the frame, its sprites that receive the mouse) and
  `set :out Physics.scr = phys`; the library reads `Physics.scr` (or an
  empty one between screens). `Body(Sprite(...))` stays: the list of the
  screen adopts the sprite. Found on the way: the quadtree is also a
  registry (it holds bodies), and a screen may overlap before its first
  quadtree (none: no bodies found), as on `exp-screen-context`; the input
  events are global, so they carry the index of the sprite, not the sprite
  (`input_of(e)`). The traces: a screen gives `pin trace_q = [...]` and
  `set :out Trace.q = trace_q`, two lines in place of a task answering
  `:trace`; `Tracer` prints `f(Trace.q)`. The 26 runs of the games give the
  same traces. The screens no longer remove their bodies at the end (13
  defers gone). The tweens: the record in the global list refers to its
  object, start, end and control (`set :out r.obj = obj`, ...); the pass
  moves them itself and emits `:tween.done` only when a tween ends, in
  place of a `:tween.step` per tween per frame. The 33 tests give the same
  traces (compiler 8c46149). Against main: 23 files, 164 lines in, 213 out.

- The vocabulary of `ray.atm` (2026-11-20, TODO 27, #1, by the session, to
  be confirmed): `env/ray.atm` copied from env-ray 8350e6f (with the patch
  of test mode), `rl.` became `ray.`, the events `:frame`, `:draw`,
  `:key.dn [key=, code=]`, `:mouse.button.dn/up`, `:quit`; the include of
  `reasings.h` added to `tools/atmos.sh`. Branch `ray-vocabulary`, merged:
  the 33 tests give the same traces.
- The fonts (2026-11-20, TODO 10, by the session, to be confirmed):
  `lib/engine.atm` loads them with `ray.font_ex` and keeps them in a table
  of Atmos (`ENG_FONTS`, by path and size); its C only lays out and draws.
  Branch `ray-font`, merged: the 33 tests give the same traces, and the
  screenshot of the test of the engine is the same. ASAN then found a text
  of size 0 in Crazy Snake: `180 / 0` gave a font of a garbage size (the C
  had loaded it at 0 through an integer cast); `eng_font` loads it at 0.
- ASAN on the compiler 8c46149 (2026-11-20, asked by atmos-lang: daab0b7,
  7e3b7b5): the 33 tests pass, no error and no leak of the sanitizer (after
  the fix of the font of size 0 above, which was the port's).

- Documents (2026-11-20, work with no input): `doc/games/` has one per
  game (the nine that lacked one); `doc/state.md` and `doc/table.md` count
  the control of Connected (2 in the JavaScript, 2 left). TODO 8, 9, 20 and
  23 (its document) done.
- ASAN (2026-11-20, TODO 11): `ASAN=1 tst/run.sh` on main (compiler
  c4e99c4): the 33 tests pass, no error and no leak of the sanitizer.

- Who to tell (2026-11-18): what concerns `pin` goes to the session
  `atmos-pin` (session_011eECogSDhkVfyt7qme5DLh); the rest of the compiler
  to `atmos-lang` (session_011eECogKVQ7ZzmWCoMST2wK); the binding of raylib
  to `env-ray` (session_011eECohyySVpgZiuUF17qc2).
  Since 2026-11-24 (atmos-lang#119): coordination, status and questions for
  the author go to `atmos` (session_011eECohhJbc4GMpAj3yyeEo); measures of
  the ports and merges into lang main stay with `atmos-lang`. Item numbers
  stay local to this session (`#N`, seen outside as `ray-lessmilk#N`), as
  the author confirmed on 2026-11-25.
- Screenshots (the author, 2026-11-26, through `atmos`): at each big step
  (a milestone, a change of what is on screen), show him a few screenshots
  in the report, in this session.
- Code excerpts (the author, 2026-11-26, through `atmos`): in each report,
  for each group of changes, a pair of short Atmos excerpts from that work,
  with file and line: one that came out idiomatic, one that came out bad
  (awkward, verbose, a workaround). Each excerpt takes a number `#N` of this
  session, listed in the index of items; each bad one says why it is bad and
  what would make it better (the language, the environment, or the port).
- Idioms (the author, 2026-11-26, `atmos#29`): read `.claude/plans/IDIOMS.md`
  of `ia-atmos/lang` before writing Atmos. When the author corrects or
  approves an excerpt of this session and a general rule comes out of it,
  send it to `atmos` (source `ray-lessmilk#N`, a before and an after).

- The second migration of `pin` (2026-11-18, compiler 94aedf1): done on
  main (47c6b0b), the 33 tests identical; reported to `atmos-lang`.

- The tag `exact` (the author, 2026-11-18): on eadb181, the twelve ports
  identical to their originals on their runs; the relaxed ports go on top.

- The Three Hearts (A3, the author, 2026-11-17): a map rebuilt from the
  student's port; replaced on 2026-11-18 by the real `levels/map.json`, from
  the site (the rebuilt one had its objects 40 px lower).
- The site (2026-11-18): www.lessmilk.com is reachable; its version of the
  twelve games gives the same traces as the copy of 2014 on all the runs
  (`tools/site.sh`, `SITE=1`), and its assets are the same.

- Dark Blue (A2, the author, 2026-11-17): a placeholder of the lost
  `tiles.png`; replaced on 2026-11-18 by the real one, from the site.

- Expressiveness over exactness (the author, 2026-11-14): once a port is
  identical to its original, it may relax the constraints of exactness in
  favor of expressiveness, as long as the intent of the original author is
  kept. Order: the five games left are done exact first; then the tag
  `exact` on `main`, and the relaxed ports on top of it, so that the study
  compares the original, the exact port, and the expressive port. Passed
  to the session `ceu-atmos` for the other ports.

- The names (A1): the author renamed the repositories of the organization;
  the documents and scripts now say `ia-atmos/lang` (the compiler),
  `ia-atmos/env-ray` (the binding of raylib, still copied in `env/` at a
  fixed commit, with its patch), and `ia-atmos/ray-lessmilk` (this one).
  The local checkouts in `ext/` and the remote of this repository keep the
  old addresses, which redirect.
- The library: raylib, through `raylib.atm` (the author, through the
  session `ceu-atmos`).
- The assets: copied into `assets/`, with credit to Thomas Palef (the
  author, in this session), although the originals say "do not copy".
- Coordinates in pixels (the author, in this session).
- `lessmilk.com` cannot be reached from the container; the author declined
  a new environment for it; the copy of the site is used.
- The compiler: `math.atan(y, x)`, aborts while iterating a pool (fixed);
  the order of awaking and of an emit and a spawn (guaranteed, in the
  manual); `$x.f` in a native, the message of a pinned escape (as designed).
