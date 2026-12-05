# Why it is shaped this way

The arguments behind [the README](../README.md). None of them is needed to use a card; each one is
the answer to "why not the obvious thing instead".

## The column is the path

![One flow-trail folder holding the board and its three columns](structure.svg)

- There is no second record of status, so nothing falls out of date.
- `git mv` moves a card, `git log --follow` keeps its history, `git diff` shows the edit.
- A branch carries its own board. Merging two branches merges two cards.
- Readable in ten years, with or without this tool or any assistant.

A status field was tried first. It survives exactly until the first person forgets to update it, and
then every reader is reading a claim about the folder instead of the folder.

## Three columns, not five

- Four closing phases were completed **0 times in 7 plans**.
- A readiness drill "required" about 11 times was run **1** time.
- A rule with a command got followed; a rule with a paragraph did not.
- The rest of that measurement: [design notes](../references/design-notes.md).

## Where it fits

Four other tools keep a plan outside the chat, each pointed at a different job. Two more keep what
the board does not.

| Tool | What it is | Reach for it when |
| --- | --- | --- |
| [Superpowers][s1] | plugin: TDD, review, subagents | one job, one stretch, process held |
| [planning-with-files][s2] | three markdown files plus hooks | notes should renew on their own |
| [OpenSpec][s3] | spec tool: requirements, deltas | the change is an agreement to keep |
| [Beads][s4] | issue tracker in git, for agents | several agents share one queue |
| [sddio][s5] | SPEC, ADR and DISCUSSION beside the code | what was settled should outlive the chat |
| [walk-through][s6] | one journey.md: what the product is, in a person's words | nobody agrees what the product is for |
| flow-trail | a board of folders, in git | the reason behind a choice, months later |

- Pick flow-trail when the answer has to survive the session, not just the task.
- Superpowers holds the process, OpenSpec holds the contract, Beads holds the queue.
- sddio holds what the code cannot say; a walk-through holds what a person needs.
- sddio's `init` offers flow-trail as its one hook: closing a card is when to reconcile.
- They are built for that. A directory of text is not.

## Evidence

- **Five months on a real product.** 52 commits, 10 closed cards, before extraction.
- **The history here begins at extraction.** The 52 commits stayed in the source repository.
- **Tested twice blind.** Both runs changed the design: [design notes][dn].
- **Three columns, not five.** Four closing phases were completed 0 times in 7 plans.
- **Every rule states its measurement.** The docs are checked by a script.
- **The record answers back.** `verify-outcome.sh` re-runs every claimed number; a card that drifted
  reports it instead of waiting to be noticed.

## What each removed rule cost

| Rule | Measured, in the source repo |
| --- | --- |
| mandatory closing phases | 0 completed in 7 plans |
| a required readiness drill | 1 run in 11 |
| one file for everything | closing meant deleting evidence |
| a `## Measurements` section | a receipt wearing a finding's name |

A rule that cannot be a `grep` or a `test -f` was deleted, not tooled. Re-adding one needs a
measurement first.

[s1]: https://github.com/obra/superpowers
[s2]: https://github.com/OthmanAdi/planning-with-files
[s3]: https://github.com/Fission-AI/OpenSpec
[s4]: https://github.com/steveyegge/beads
[s5]: https://github.com/benxgao/sddio
[s6]: https://github.com/benxgao/walk-through
[dn]: ../references/design-notes.md
