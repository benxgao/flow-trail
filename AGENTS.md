# AGENTS.md

- This repository ships a skill, not an app. `SKILL.md` is the product; `README.md` is the pitch.
- The skill is markdown. Any harness that can read a file can follow it; no plugin is required.
- Working in this repo: `docs/writing.md` is binding, and `bash scripts/prose-lint.sh` checks it.
- `docs/install.md` opens with the block a user pastes at their agent; it runs `scripts/install.sh`.
  That script is the only install path the docs describe; keep a change to one in the other.
- A rule change cites a measurement or a run, per [CONTRIBUTING.md](CONTRIBUTING.md).
- `examples/login-refactor/` is a real board. Its numbers came from runs; do not retype them.
- `.claude-plugin/` is Claude Code's marketplace manifest. One install route, not the skill.
- This repository is public. Do not copy private consumer names, paths, domains, transcripts, or
  requirements into docs, examples, cards, or release notes.
- Use generic descriptions or public links.

## Work tracking

Work larger than one commit is tracked in `flow-trail/` as a board: `backlog/`, `doing/`, `done/`.
Read `flow-trail/README.md` first.
Resume a card from `flow-trail/doing/<card>/progress.md`.
Deciding not to track a change is also a decision: one line in `flow-trail/skips.md`.
