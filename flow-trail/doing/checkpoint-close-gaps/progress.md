---
card: checkpoint-close-gaps
status: open
phases:
  - { id: P1, name: "Lint: abandoned attempts become rows too", code: "[x]", verified: "[x]" }
  - { id: P2, name: "Collector: no rows for a clean phase", code: "[x]", verified: "[x]" }
  - { id: P3, name: "Rules and release 0.8.3", code: "[x]", verified: "[x]" }
  - { id: CL, name: "Close", code: "[ ]", verified: "[ ]" }
next: "CL — close the card"
---

# Progress: checkpoint-close-gaps

## Baseline

Measured in the repository root, before the first edit.

| Metric | Before | Command | Output |
| --- | --- | --- | --- |
| Checkpoint routes accepted by lint E16 | 4 (`next`, `fixed in Pn`, `carried to Pm`, `dropped: why`) | `grep -c "attempt" scripts/flow-trail-lint.sh` | `0` |
| Rows for a clean phase in the collector | 0 | `grep -c 'none' scripts/checkpoints-report.sh` | `0` |
| Board lint | 0 error, 0 warning | `bash scripts/flow-trail-lint.sh flow-trail` | `0 error, 0 warning` |

## Phases

### P1 — Lint: abandoned attempts become rows too

**Goal**: an attempt that was tried and dropped gets its own checkpoint route instead of staying
in the session log only.

**Files**: `scripts/flow-trail-lint.sh` (modify) — accept `attempted: <why>` as a route, allow
the ID prefix `P<n>-a<k>` for it, require a non-empty reason; `examples/login-refactor/` maybe
not needed.

**Verify**:

```bash
bash scripts/flow-trail-lint.sh /tmp/fx-attempt/flow-trail   # one row per fixture
bash scripts/prose-lint.sh
```

**Checklist**:

- [x] **1.1 — `attempted` row**: route `attempted: <why>` with an ID `P3-a1` passes lint.
- [x] **1.2 — reason required**: `attempted` with no reason fails E16.
- [x] **1.3 — no adapted-in**: an `attempted` row never needs `Adapted in` / `Evidence after`.

### P2 — Collector: no rows for a clean phase

**Goal**: phases whose Verify found nothing show up as rows instead of being invisible in the
jsonl, so trial coverage is counted against all phases.

**Files**: `scripts/checkpoints-report.sh` (modify) — read a `none` row (`| P1-none | P1 | ...`)
or emit one from a `none — Verify did not cover:` line; keep JSONL shape.

**Verify**:

```bash
bash scripts/checkpoints-report.sh --summary /tmp/fx-none/flow-trail   # row count = phases
```

**Checklist**:

- [x] **2.1 — row shape**: `| P1-none | P1 | none | <output> | — | | |` is accepted.
- [x] **2.2 — prose fallback**: a `Verify did not cover:` sentence under the table is picked up.
- [x] **2.3 — clean board unchanged**: an existing card with no `none` rows prints the same count.

### P3 — Rules and release 0.8.3

**Goal**: the two routes are in `SKILL.md` and the docs; the release tag carries them.

**Files**: `SKILL.md` (modify) — `attempted:` route, `none` row; `docs/how-it-works.md`,
`docs/pilot.md`, `CHANGELOG.md`, `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json`.

**Verify**:

```bash
bash scripts/flow-trail-lint.sh flow-trail   # 0 error, 0 warning
bash scripts/prose-lint.sh
bash scripts/template-lint.sh
```

**Checklist**:

- [x] **3.1 — SKILL.md**: the route is documented beside `dropped:`.
- [x] **3.2 — version**: manifests say 0.8.3; CHANGELOG has the section.
- [x] **3.3 — tag**: v0.8.3 tagged and pushed.

### CL — Close

- [ ] Durable evidence moved to `findings.md`
- [ ] `## Outcome` carries Before, After and Command
- [ ] Every decision has a `## Decisions` row with its rejected alternative
- [ ] `## Residual` written; "nothing" is valid, silence is not
- [ ] No open checkpoint row; durable findings moved to `findings.md`
- [ ] `git rm flow-trail/doing/checkpoint-close-gaps/progress.md`
- [ ] `git mv flow-trail/doing/checkpoint-close-gaps flow-trail/done/checkpoint-close-gaps`

## Checkpoints

| ID | Found in | Problem | Evidence | Route | Adapted in | Evidence after |
| --- | --- | --- | --- | --- | --- | --- |

### 2026-12-29 23:35 — P3

- Did: `SKILL.md` — Route list adds `attempted: <why>` and `none`; `none` row shape (`P<n>-none`);
  25 checks. `docs/how-it-works.md`, `docs/pilot.md` — the two routes and summary columns.
  `docs/upgrade.md` — 0.8.3 row. `docs/install.md` — twenty-five checks. `CHANGELOG.md` —
  0.8.3 section. Manifests — version 0.8.3.
- Verified by: prose-lint `45 file(s), 0 findings`; template-lint `1 file(s), 0 findings`;
  board lint `0 error, 0 warning`; both example boards 0 error.
- Used: none.
- Tried and dropped: nothing yet.
- Next: tag and release v0.8.3, then CL.
- Blocked on: none.

### 2026-12-29 23:30 — P2

- Did: `scripts/checkpoints-report.sh` — summary gains `attempted` and `none` columns; a `none`
  row (`P<n>-none`) is collected; a `P<n> Verify did not cover:` sentence under the table becomes
  one when the table has none. `scripts/flow-trail-lint.sh` — IDs accept `P<n>-none`; `none`
  route requires a `-none` ID and vice versa.
- Verified by: `/tmp/fx-none` → `none 2`; `/tmp/fx-attempt` → `attempted 1 none 1`; both
  fixtures 0 error; repo board 0 error; prose 45/0; template 1/0.
- Used: none.
- Tried and dropped: counting the prose sentence in addition to the table row — duplicated the
  `none` count (3 instead of 2); the fallback now skips IDs the table already has.
- Next: P3 — docs and release.
- Blocked on: none.

### 2026-12-29 23:25 — P1

- Did: `scripts/flow-trail-lint.sh` — E16 accepts `attempted: <why>` and `none` as routes; IDs may
  be `P<n>-a<k>`; `attempted` without a reason fails; header count 24 → 25.
- Verified by: fixture `/tmp/fx-attempt/flow-trail` → `0 error, 0 warning` (legal rows) and
  `E16 checkpoint attempted route needs a reason ... -> P2-1` (bare `attempted`); repo board,
  both example boards 0 error; prose-lint 45 files 0 findings; template-lint 1 file 0 findings.
- Used: none.
- Tried and dropped: nothing yet.
- Next: P2.
- Blocked on: none.

## Session notes

### 2026-12-29 23:20 — plan

- Did: created the card from the trial findings of `architecture-map-readability-repair`.
- Verified by: baseline above.
- Used: none.
- Tried and dropped: nothing yet.
- Next: P1.
- Blocked on: none.
