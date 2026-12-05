---
card: retry-budget
status: open
phases:
  - { id: P1, name: "Read the budget from config", code: "[v]", verified: "[ ]" }
  - { id: P2, name: "Delete the caller retries", code: "[ ]", verified: "[ ]" }
  - { id: CL, name: "Close", code: "[ ]", verified: "[ ]" }
next: "P1 — run the gateway test, then delete the caller retries"
---

# Progress: retry-budget

## Baseline

Measured in the repository root, before the first edit.

| Metric | Before | Command | Output |
| --- | --- | --- | --- |
| Files naming retry | 6 | `grep -rl 'retry' src/ \| wc -l` | `6` |
| Attempts per request | 3 | `grep -c 'attempts' client/config.js` | `3` |

## Phases

### P1 — Read the budget from config

**Goal**: the gateway reads `retry_budget` from its own config, one value.

**Files**: `gateway/conf.yml` (modify) — add `retry_budget`;
`gateway/retry.js` (create) — the reader.

**Verify**:

```bash
npm test -- --filter retry   # 2 pass, 0 fail
```

**Checklist**:

- [v] **1.1 — the reader exists**: reads `retry_budget`, defaults to 3.

### P2 — Delete the caller retries

**Goal**: no caller retries on its own; the gateway is the only place counting.

**Files**: `client/config.js` (modify) — drop `attempts`.

**Verify**:

```bash
grep -c 'attempts' client/config.js   # 0
```

**Checklist**:

- [ ] **2.1 — the client stops retrying**.

### CL — Close

- [ ] Durable evidence moved to `findings.md`
- [ ] `## Outcome` carries Before, After and Command
- [ ] Every decision has a `## Decisions` row with its rejected alternative
- [ ] `## Residual` written; "nothing" is valid, silence is not
- [ ] `git rm flow-trail/doing/retry-budget/progress.md`
- [ ] `git mv flow-trail/doing/retry-budget flow-trail/done/retry-budget`

## Session notes

### 2026-12-05 20:10 — P1.1

- Did: `gateway/retry.js` reads `retry_budget`; `gateway/conf.yml` carries it.
- Verified by: none — written, not run.
- Tried and dropped: a per-caller override. Dropped because it recreates the six caps.
- Next: `npm test -- --filter retry`.
- Blocked on: none.
