# Running a checkpoint trial

A trial runs the checkpoint loop on real cards and collects what the cards cannot say alone.
The collector reads the rows; this page says when to run it and what to write down.

## The questions

| Question | Data | Read it as |
| --- | --- | --- |
| Was the loop used? | rows per card, phases with a row | zero rows on a card with problems means the step was skipped |
| Did a problem reach the next phase? | `next` and `carried` rows, `open` | rows still `open` at close mean the merge step is not happening |
| Did the lint tell the truth? | lint errors, false positives in notes | a wrong E16/E17/E18 is a rule to reword before checkpoints become default |
| What did it cost? | notes | edits, re-measurements, time the loop added |

## Collect

- Rows live in `flow-trail/doing/<card>/progress.md` and are deleted at close.
- Run the collector **before** `git rm flow-trail/doing/<card>/progress.md`. The row is gone the
  moment the file is gone, and the collector is the only thing that copies it out.
- One snapshot per card at close is enough; after each phase shows rows still open.
- Keep the output outside the project and outside this repository.

```bash
bash <skill>/scripts/checkpoints-report.sh flow-trail >> <pilot>/checkpoints.jsonl
```

- If the card was closed without collecting, the rows cannot be recovered from git: they lived
  only in the deleted `progress.md`. Reconstruct from the session transcript and say so.

- `--summary` prints the same rows as counts per card.
- One JSON object per row: `snapshot`, `project`, `card`, `id`, `found_in`, `problem`, `evidence`,
  `route`, `target`, `adapted_in`, `evidence_after`, `open`, `malformed`, `raw`.
- Summary columns: `next`, `fixed`, `carried`, `dropped`, `attempted`, `none`, `open`. A `none` row
  is the `P<n>-none` table row, or a `P<n> Verify did not cover:` sentence when no row exists.
- `open` is true when a routed row has no `Adapted in` or no `Evidence after`.
- A malformed row is kept with its reason in `malformed` and the table line in `raw`.
- A `|` inside a cell is written `\|` in the table and printed as a pipe in the JSON.

## Notes template

Copy one block per card into the pilot notes file.

```markdown
## <project> — <card>

- Dates: <start> .. <close>
- Phases: <n>
- Rows: <n> — next <n>, fixed <n>, carried <n>, dropped <n>
- Adapted: <n> of <n> routed rows; open at close: <n>
- Lint errors: <n>; false positives: <n>

### False positives

- <rule and message> — <what the rule assumed, what was true>

### Missed by the lint

- <a row that should have been flagged, or a fix made without a row>

### What changed in the work

- <one case where a recorded problem changed the next phase's plan>

### Cost

- <what the loop added: edits, re-measurements, minutes>
```

## Reading the result

- Under about ten rows, read the rows instead of the rates.
- Rows that are all `fixed in Pn` mean the bounded fix rule is wider than the problem it solves.
- A `dropped` row that keeps its reason is a decision; a dropped row without one is a lint error.
- Zero rows across several cards is a result: the step was skipped, not that the phases were clean.
- A false positive costs trust in every later line; record the message and the card line together.
