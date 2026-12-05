# flow-trail

One card, one folder, plain markdown in git. The folder it sits in is its column.

```
backlog/<card>/README.md      an idea, one page, no plan      until someone starts it
doing/<card>/README.md        the plan and its conclusions    forever
doing/<card>/findings.md      the evidence behind them        forever
doing/<card>/progress.md      where the work stopped          deleted at close
done/<card>/                    the same card, closed         forever
```

A card moves with `git mv`, never a copy:

```bash
git mv backlog/<card> doing/<card>     # start
git rm doing/<card>/progress.md        # close
git mv doing/<card> done/<card>        # close
```

Words you will meet, once each:

| Word | Means |
| --- | --- |
| card | one piece of work, one folder: `backlog/`, `doing/` or `done/` |
| column | the folder a card is in; the path is the status, nothing else records it |
| `next:` | one line in `progress.md`: the single next action for the next session |
| `[v]` | written, not run |
| `[x]` | written **and** run; the command printed what the card says |
| finding | something you learned that the code cannot tell a reader |
| skip | a change too small for a card: one row in `skips.md` |

The protocol — how to open a card, the markers, what to measure —
is the `flow-trail` skill: https://github.com/benxgao/flow-trail
