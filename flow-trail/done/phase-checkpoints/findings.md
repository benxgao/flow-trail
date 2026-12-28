# Findings: phase-checkpoints

What this card learned. Conclusions live in [`README.md`](./README.md). Ordered by what it costs a
reader **not** to know — not by when it was found. Each entry ends with what cites it, so a claim
that has stopped mattering can be found and retired instead of outliving its usefulness.

## Receipts

| What | Command | Output | Date |
| --- | --- | --- | --- |
| Baseline prose lint | `bash scripts/prose-lint.sh` | `36 file(s), 0 findings` | 2026-12-29 |
| Baseline template lint | `bash scripts/template-lint.sh` | `1 file(s), 0 findings` | 2026-12-29 |
| Valid checkpoint fixture | `bash scripts/flow-trail-lint.sh /tmp/fx1/flow-trail` | `0 error, 0 warning` | 2026-12-29 |
| Unlinked `next` row | `bash scripts/flow-trail-lint.sh /tmp/fx2/flow-trail` | `E17 checkpoint P1-1 is routed to P2 but P2's plan does not name it` | 2026-12-29 |
| Malformed row | `bash scripts/flow-trail-lint.sh /tmp/fx3/flow-trail` | `E16 ... missing problem, evidence or route`; `E16 ... route is not next/fixed/carried/dropped` | 2026-12-29 |
| Open row after target verified | `bash scripts/flow-trail-lint.sh /tmp/fx4/flow-trail` | `E18 checkpoint P1-1 is still open after P2 was verified` | 2026-12-29 |
| Old card without the section | `bash scripts/flow-trail-lint.sh /tmp/fx6/flow-trail` | `0 error, 0 warning` | 2026-12-29 |
| Duplicate ID | `bash scripts/flow-trail-lint.sh /tmp/fx7/flow-trail` | `E16 duplicate checkpoint ID: ... P1-1` | 2026-12-29 |
| P3 prose lint (before close) | `bash scripts/prose-lint.sh` | `42 file(s), 0 findings` | 2026-12-29 |
| Final repo board | `bash scripts/flow-trail-lint.sh flow-trail` | `0 error, 0 warning` | 2026-12-29 |
| Final example boards | `bash scripts/flow-trail-lint.sh examples/login-refactor/flow-trail`; `examples/minimal/flow-trail` | `0 error, 0 warning` each | 2026-12-29 |
