# ray-lessmilk

The twelve games of lessmilk.com ported to Atmos over raylib (env-ray).
The plans and the open items are in `.claude/plans/TODO.md`.

## Replies to the author (the author, 2026-12-10, atmos#206)

- Much shorter replies and progress messages: the outcome first, in a
  few lines; no recap of what he already knows.
- What is pending on him goes in **bold**, so it stands out: a question,
  a decision, an approval.
- Tables only for facts that are a list; no long explanations unless he
  asks ("explique").
- Reply in Portuguese; documents, commits and code in English.
- No button prompts. A question goes in plain text, with its options
  always enumerated (1, 2 or A, B), so that he answers with the number
  or the letter and may add to it (the author, 2026-12-16).

## Before reworking a state machine (the author, 2026-12-18, "3A")

`PORTS.md` section 0 of lang: before porting or reworking any state
machine, write its transitions as a table (from, event, to), then the
nested skeleton (labels, `watching`, `loop`, `...` for bodies), and show
both to the author; the code waits for his review. Suspended during the
general review of 2026-12-18: the table and the skeleton go in
`doc/<name>-labels.md`, and the author reads them at the end.
