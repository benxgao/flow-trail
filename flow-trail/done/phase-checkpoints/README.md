# Card: record each phase's problems and adapt the next phase's plan

A phase's Verify says whether its own scope holds, but nothing in the card records what the check
exposed or makes the next phase absorb it. This card adds a checkpoint table to the card's state
file, a rule for what is fixed in place and what is recorded, and lint checks that a recorded
problem reaches the next phase's plan.

Detail behind these conclusions: [`findings.md`](./findings.md).

## Outcome

Measured 2026-12-29 after P3, before close. The release and the consumer trial are named in
`## Residual`.

| Metric | Before | After | Command | Verify |
| --- | --- | --- | --- | --- |
| `Checkpoints` mentions in `SKILL.md` | 0 | 6 | `grep -c 'Checkpoints' SKILL.md` | `test "$(grep -c 'Checkpoints' SKILL.md)" -ge 6` |
| Checkpoint error codes in `scripts/flow-trail-lint.sh` | 0 | 3 | `grep -oE 'E1[678]' scripts/flow-trail-lint.sh \| sort -u \| wc -l` | `test "$(grep -oE 'E1[678]' scripts/flow-trail-lint.sh \| sort -u \| wc -l \| tr -d ' ')" -eq 3` |
| Repo board lint | no board | 0 error, 0 warning | `bash scripts/flow-trail-lint.sh flow-trail` | `bash scripts/flow-trail-lint.sh flow-trail \| grep -q '0 error, 0 warning'` |
| Login example board lint | 0 error, 0 warning | 0 error, 0 warning | `bash scripts/flow-trail-lint.sh examples/login-refactor/flow-trail` | `bash scripts/flow-trail-lint.sh examples/login-refactor/flow-trail \| grep -q '0 error, 0 warning'` |
| Minimal example board lint | 0 error, 0 warning | 0 error, 0 warning | `bash scripts/flow-trail-lint.sh examples/minimal/flow-trail` | `bash scripts/flow-trail-lint.sh examples/minimal/flow-trail \| grep -q '0 error, 0 warning'` |
| Template lint | 0 findings | 0 findings | `bash scripts/template-lint.sh` | `bash scripts/template-lint.sh \| grep -q '0 findings'` |
| Prose lint | 0 findings | 0 findings | `bash scripts/prose-lint.sh` | `bash scripts/prose-lint.sh \| grep -q '0 findings'` |

## Contract

1. **The checkpoint table lives in the card's state file.** `## Checkpoints` carries seven
   columns — ID, Found in, Problem, Evidence, Route, Adapted in, Evidence after — and no rows is
   valid. Gate: `grep -q '^## Checkpoints' SKILL.md`.
2. **A direct fix is bounded.** Fix in place only when the problem is in this phase's layer, the
   same Verify proves it, and no decision or contract changes; everything else gets a row. Gate:
   `grep -q 'Fix in place only when' SKILL.md`.
3. **Every routed row reaches the target phase's plan.** A `next`, `fixed in Pn` or `carried to Pm`
   row's ID appears in the target phase's section. Gate: lint E17.
4. **An open row cannot outlive its target phase.** A row without `Adapted in` and `Evidence after`
   fails once its target phase is verified. Gate: lint E18.
5. **Old cards still pass.** A card without `## Checkpoints` lints as before. Gate: the two example
   boards print `0 error, 0 warning`.

## Decisions

| Decision | Why | Rejected alternative | Enforced by |
| --- | --- | --- | --- |
| Keep the table in the state file, not a fourth file | State dies at close; durable findings move to `findings.md` | A separate `checkpoints.md` per card | `## Contract` 1 |
| Allow a bounded direct fix, not only "record and wait" | A typo or in-scope regression does not need a phase boundary | The trial protocol that routed every problem to the next phase | `## Contract` 2 |
| Check only cards that carry `## Checkpoints` | Existing cards and examples stay valid without a migration | Requiring the section on every card | `## Contract` 5 |
| No open-row warning while the card is in flight | An open row is normal after its phase; E18 catches the violation | A warning on every open row | `scripts/flow-trail-lint.sh` |
| No changelog entry or version bump in this card | Ben owns the release; entries wait for the tag | Pre-staging `0.8.0` in this branch | `CHANGELOG.md` untouched |

## Lessons

None yet.

## Residual

- **Release and consumer trial** — Ben owns the tag and release; after a release, upgrade one
  consumer project and run the loop on a card, then measure rows, adaptations and false positives.
- **The lint checks the field, not the proof** — `Evidence after` must be present, but whether the
  command actually proves the fix is still for the next reader or a re-run.
- **Template 1 is now over the 70-line guideline** — the checkpoint table is the reason; tighten
  the baseline or phase wording later if the length matters.

## Where the proof lives

| Question | Where |
| --- | --- |
| Does the rule hold? | `SKILL.md` Template 1, `## While working`, `## Close` |
| Do the checks catch a missing plan link? | lint fixture receipts in [`findings.md`](./findings.md) |
| How was it measured? | the Command column in `## Outcome` |
| Why was it done this way? | `## Decisions` above |
| What did we actually see? | [`findings.md`](./findings.md) |
