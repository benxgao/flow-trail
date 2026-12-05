# Card: move the retry budget from the client to the gateway

The client retried every 5xx three times on its own, so one gateway timeout became four requests
upstream. This moves the budget to the gateway, which is the only place that can see every caller.

## Outcome

Moving in progress: the budget is read from config, and no caller uses it yet.

| Metric | Before | After | Command |
| --- | --- | --- | --- |
| Files retrying on their own | 6 | 6 | `grep -rl 'retry' src/ \| wc -l` |
| Retries per request | 3 | planned | `curl -s localhost:8080/health` |

## Contract

1. **One budget.** Retries are counted by the gateway, not by each caller — gate:
   `grep -c 'retry_budget' gateway/conf.yml` → `1`.

## Decisions

| Decision | Why | Rejected alternative | Enforced by |
| --- | --- | --- | --- |
| The budget lives at the gateway | It sees every caller | A per-caller cap: six caps to keep in sync | `gateway/conf.yml :: retry_budget` |
| Three attempts, fixed | Matches the client it replaces | Exponential backoff: a config nobody tuned | `gateway/conf.yml :: attempts:` |

## Lessons

None yet.

## Residual

- **Callers still retry on their own** — deleted once the gateway budget ships.

## Where the proof lives

| Question | Where |
| --- | --- |
| Does the budget hold? | `test/gateway/retry.test.js` |
| How was it measured? | `## Baseline` in `progress.md` |
| Why was it done this way? | `## Decisions` above |
| What did we actually see? | no evidence yet |
