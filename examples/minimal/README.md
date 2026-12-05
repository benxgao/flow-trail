# The smallest board

One card in `doing/`, nothing in `backlog/` or `done/`. Copy this folder to start a project with the
shape already in place, instead of an empty `flow-trail/`.

```bash
cp -r examples/minimal/flow-trail /path/to/your/project/
cp examples/minimal/AGENTS.md /path/to/your/project/AGENTS.md
```

| Path | What it is for |
| --- | --- |
| `flow-trail/README.md` | the board note: the four paths, three moves, the words |
| `flow-trail/skips.md` | one row: a change that was deliberately not a card |
| `flow-trail/usage.md` | the log, empty |
| `flow-trail/doing/retry-budget/` | one card: README, findings, progress |
| `AGENTS.md` | the pointer the next session reads |

Open an assistant here and say `where were we?`. The answer comes from `progress.md`, not the chat.

Then `cp -r flow-trail/doing/retry-budget flow-trail/doing/<your-card>`, edit the three files, and
the old card's state is the shape yours already has.

- This is the **lite** path: README and progress carry the work. `findings.md` stays empty.
- A board that grows into `backlog/` and `done/` is the same board. Nothing is migrated.
- [login-refactor](../login-refactor/) is the full shape: three columns, a runnable app.
