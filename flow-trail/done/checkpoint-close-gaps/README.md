# Card: close the checkpoint gaps the first trial exposed

The first trial card (`architecture-map-readability-repair`) recorded 10 rows over 7 phases with
zero open at close, but two things never reached the table: the attempts that were tried and
dropped, and the phases whose Verify found nothing. This card adds a row for each so the
collector sees the whole card.

Detail behind these conclusions: [`findings.md`](./findings.md).

## Outcome

Planned: the trial's 10 rows and its 5 untabled attempts are the before-number.

| Metric | Before | After | Command | Verify |
| --- | --- | --- | --- | --- |
| Routes accepted by lint E16 | 4 | 5 | `grep -c 'attempted' scripts/flow-trail-lint.sh` | `grep -q 'attempted:' scripts/flow-trail-lint.sh` |
| Clean-phase rows in the collector | 0 | planned | `bash scripts/checkpoints-report.sh --summary /tmp/fx-none/flow-trail` | `bash scripts/checkpoints-report.sh --summary /tmp/fx-none/flow-trail \| grep -q TOTAL` |

## Contract

1. **A dropped attempt is a row.** `attempted: <why>` is a route; its reason names what was tried.
   Gate: `grep -q 'attempted:' scripts/flow-trail-lint.sh`.
2. **A clean phase is a row.** `none — Verify did not cover: ...` stays valid and is collected.
   Gate: `grep -q 'none' scripts/checkpoints-report.sh`.
3. **Old boards still lint.** A card with none of the new rows prints the same counts.
   Gate: the two example boards print `0 error, 0 warning`.

## Decisions

| Decision | Why | Rejected alternative | Enforced by |
| --- | --- | --- | --- |
| Add `attempted:` as a route instead of a new section | Session notes already hold `Tried and dropped`; one table keeps one place to write state | A separate `## Attempts` table (two copies of the same rows) | `scripts/flow-trail-lint.sh` |
| Keep the `none` sentence, add a row shape | Existing cards already wrote the sentence; the collector can read both | A required `none` row per phase | `SKILL.md` |

## Lessons

None yet.

## Residual

- **Released and installed** — v0.8.3 tagged and pushed; btob-accounts --relink run.
- **Summary columns changed** — `--summary` gained `attempted` and `none` before `open`; a parser
  that counts columns by position must read the header.

## Where the proof lives

| Question | Where |
| --- | --- |
| Does the route lint? | fixture rows in [`findings.md`](./findings.md) |
| How was it measured? | `## Outcome` commands |
| Why was it done this way? | `## Decisions` above |
| What did we actually see? | [`findings.md`](./findings.md) |
