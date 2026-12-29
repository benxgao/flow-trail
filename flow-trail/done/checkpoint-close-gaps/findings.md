# Findings: checkpoint-close-gaps

What this card learned. Conclusions live in [`README.md`](./README.md). Ordered by what it costs a
reader **not** to know — not by when it was found. Each entry ends with what cites it, so a claim
that has stopped mattering can be found and retired instead of outliving its usefulness.

## F1 — A clean phase left no row for the collector

- **Saw** (2026-12-29, `scripts/checkpoints-report.sh`) — a card whose `Verify` found nothing
  wrote `none — Verify did not cover:` in prose; the collector read table rows only, so 7
  phases produced 10 rows and 2 were invisible.
- **Means** — a `none` row (`P<n>-none`) is collected, and a `P<n> Verify did not cover:`
  sentence becomes one when the table has none; the summary gained a `none` column.
- **Cost if unknown** — trial coverage is read as missing phases rather than clean ones.
- **Not in the code because** — the shape of the `none` sentence is a writing convention.
- **Cited by** — `scripts/checkpoints-report.sh :: P[0-9]+ Verify did not cover:`
- **Check** — `bash scripts/checkpoints-report.sh --summary /tmp/fx-none/flow-trail`
  prints `none 2` — dies when the collector drops the `none` column.

## F2 — Attempts tried and abandoned only lived in the session log

- **Saw** (2026-12-29, trial card `architecture-map-readability-repair`) — five attempts (the
  `glued` glyph-x test, the 24px rings, `aria-label` wordings, the push-to-edge resolve, the
  899px list breakpoint) existed only as `Tried and dropped:` lines; none reached the rows.
- **Means** — `attempted: <why>` is a route with IDs `P<n>-a<k>`; the lint requires a reason,
  the summary counts it in its own column, and a row never needs `Adapted in`.
- **Cost if unknown** — the most expensive lessons die with `progress.md`.
- **Not in the code because** — which attempts were worth paying for is a judgement.
- **Cited by** — `scripts/flow-trail-lint.sh :: attempted:*`
- **Check** — `grep -q attempted: scripts/flow-trail-lint.sh` — dies when the route is gone.

## F3 — A `none` row and a sentence describing the same thing are counted once

- **Saw** (2026-12-29, `/tmp/fx-none`) — with the table row `P1-none` present and the
  `P1 Verify did not cover:` sentence also present, the summary counted 3 rows for 2 phases until
  the fallback skipped IDs already in the table.
- **Means** — the fallback checks `seen_tbl` before emitting.
- **Cost if unknown** — double-counted clean phases inflate coverage.
- **Not in the code because** — a dedupe rule between two sources.
- **Cited by** — `scripts/checkpoints-report.sh :: seen_tbl`
- **Check** — `grep -q seen_tbl scripts/checkpoints-report.sh` — dies when it is removed.

## Receipts

| What | Command | Output | Date |
| --- | --- | --- | --- |
| Attempt route on fixture | `bash scripts/flow-trail-lint.sh /tmp/fx-attempt/flow-trail` | `0 error, 0 warning`; bare `attempted` gave `E16 ... needs a reason` | 2026-12-29 |
| Clean rows on fixture | `bash scripts/checkpoints-report.sh --summary /tmp/fx-none/flow-trail` | `clean 2 ... none 2` | 2026-12-29 |
| Repo board lint | `bash scripts/flow-trail-lint.sh flow-trail` | `0 error, 0 warning` | 2026-12-29 |
| Prose / template lint | `bash scripts/prose-lint.sh`; `bash scripts/template-lint.sh` | `45 file(s), 0 findings`; `1 file(s), 0 findings` | 2026-12-29 |
| Release | `gh release create v0.8.3` | `https://github.com/benxgao/flow-trail/releases/tag/v0.8.3` | 2026-12-29 |
| Consumer install | `bash ~/.flow-trail/scripts/install.sh --relink .` | `flow-trail 0.8.3 install`; all `already linked` | 2026-12-29 |
