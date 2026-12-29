# Changelog

- Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
- Versioning: [SemVer](https://semver.org/).

## Unreleased

## 0.8.3 — 2026-12-29

The first completed trial card (`architecture-map-readability-repair`, 10 rows over 7 phases)
showed two gaps in what the collector could see: the attempts that were tried and abandoned only
lived in the session log, and a phase whose Verify was clean left no row at all.

### Added

- `scripts/flow-trail-lint.sh`: E16 accepts `attempted: <why>` and `none` as routes; IDs may be
  `P<n>-a<k>` (attempt) or `P<n>-none` (clean); `attempted` without a reason fails.
- `scripts/checkpoints-report.sh`: summary gains `attempted` and `none` columns; a `none` row or a
  `P<n> Verify did not cover:` sentence becomes a `P<n>-none` row (not counted twice).
- `SKILL.md`, `docs/how-it-works.md`, `docs/pilot.md`: the two routes, the ID shapes, and the
  summary columns.
- `docs/upgrade.md`: the 0.8.3 row.

## 0.8.2 — 2026-12-29

The checkpoint loop's first real card exposed three gaps: the lint named the error without the
fix, `dropped:` did not say that a changed approach belongs there, and the close step did not
name the collector run before `git rm progress.md`.

### Changed

- `scripts/flow-trail-lint.sh`: E16, E17 and E18 print a `-> fix:` line with the edit or the
  command that clears the error.
- `SKILL.md` and `docs/how-it-works.md`: `dropped: <why>` covers two outcomes — let go, or changed
  the approach, with the replacement named in the reason; `Adapted in` is the phase ID alone.
- `SKILL.md`: the `CL — Close` checklist and the Close rules name the collector run before
  `git rm progress.md`.
- `docs/pilot.md`: the collector is the only copy of the rows; a card closed without it is
  reconstructed from the transcript and labelled as such.

## 0.8.1 — 2026-12-29

A checkpoint trial can now collect its rows, and the checkpoint lint reads evidence the way the
card writes it.

### Added

- `scripts/checkpoints-report.sh`: reads `## Checkpoints` rows from `doing/` cards as JSONL, or
  counts per card with `--summary`.
- `docs/pilot.md`: the trial questions, the collection step and the notes template.

### Fixed

- `scripts/flow-trail-lint.sh`: E16 reads `\|` as a literal pipe in a cell instead of a cell
  boundary.
- `scripts/flow-trail-lint.sh`: E17 applies to `next` and `carried` rows only; a `fixed in Pn` row
  is still checked by E18.
- `scripts/flow-trail-lint.sh`: E18 accepts `verified` in single or double quotes; E16 rejects a
  `dropped` route with no reason and an `Adapted in` that misses the route target.
- `SKILL.md` and `docs/how-it-works.md`: a `|` inside a checkpoint cell is written `\|`; `fixed in
  Pn` fills `Adapted in` with `Pn`.

## 0.8.0 — 2026-12-29

A phase's Verify could expose a problem and the next phase's plan had no way to absorb it. Cards
now keep a checkpoint table: each problem carries evidence and a route, and the next phase's plan
names every `next` row before new scope. The linter checks the row and the link.

### Added

- `SKILL.md` Template 1: `## Checkpoints` table with `ID`, `Found in`, `Problem`, `Evidence`,
  `Route`, `Adapted in`, `Evidence after`; routes `next`, `fixed in Pn`, `carried to Pm`, and
  `dropped: <why>`.
- `scripts/flow-trail-lint.sh`: `check_checkpoints` adds E16 (row shape, duplicate ID, unknown
  phase, bad route), E17 (a routed row whose target phase does not name it), and E18 (a row still
  open after its target phase is verified).
- `docs/how-it-works.md`: a Checkpoints section with one filled row.
- `examples/minimal/`: a lite board with one card.

### Changed

- `SKILL.md`: working rules say when a fix is made in place and when it is recorded; before
  starting Pn+1, merge every `next` row into its plan; close requires no open row.
- `SKILL.md`: the lint section lists the checkpoint checks; 24 checks.
- `CONTRIBUTING.md`: how to run the checkpoint fixtures.
- `README.md`: a scenario for keeping the discussion in the plan; the first-card and level
  sections, and the comparison with sddio and walk-through.
- `docs/rationale.md`: the design notes behind the shape.
- Public design notes and release notes drop source-project history.

## 0.7.5 — 2026-12-03

A project that already ran sddio or walk-through had no way to tell a closing card from any other
day. Install now declares the edge in both directions, and the close checklist names what each
product expects.

### Added

- `scripts/seek-hooks.sh`: at install, finds `.sddio/context/config.json` and
  `walkthrough/journey.md`, then declares the handshake where each product keeps its own state —
  one line in `AGENTS.md` for sddio, a marked edge in `flow-trail/README.md` for walk-through.
  Absent products stay silent; a second run reports `already`.
- `scripts/install.sh`: runs the seek after the board exists and prints a `seek` line with the
  other reports. `--dry-run` says what would be written.

### Changed

- `SKILL.md`: the close checklist asks for `sddio check` when the project declares it, and one line
  in `walkthrough/journey.md` plus `Card/review` when that file exists.
- `docs/how-it-works.md`: "One close, several products" — a hook is present when the file that
  declares it is present, and installing either product later is one installer run.
- `README.md`: the comparison table gains sddio and walk-through, and a new section says the plan
  needs the strong model while the sessions after it do not.

## 0.7.4 — 2026-11-30

A card promoted from `backlog/` to `doing/` arrived as a ticket with no `progress.md`. The rule
named the move and told the agent to keep the page as the README, then stopped; step 3 wrote the
state file only for a card created directly in `doing/`. The linter saw the result (E1) but the
index never asked for the file, so a promoted card was a ticket with no state.

### Changed

- `SKILL.md`: the promotion bullet now writes `progress.md` and `findings.md` from templates 1 and
  3, and says the move is not done until both exist.
- `SKILL.md`: a ticket is defined once, at the top and in step 3 — a card in `doing/` with a
  `progress.md`; creating one there and promoting one into it are the same act.

## 0.7.3 — 2026-11-30

A "create a plan" request wrote two folders: the card, and a `plans/` document beside it. The
index bound the trigger to a card but never to a path, and the one prohibition was the filename
`plan.md` — a directory passed it. No check could see the result: every check started at
`flow-trail/`, so a plan beside the board scored 0 errors and exit 0.

### Added

- `scripts/flow-trail-lint.sh`: E15 fails on `plans/`, `docs/plans/`, `plan.md`, `PLAN.md` or
  `docs/plan.md` beside the board.
- Measured on a fixture holding a valid backlog card and one `plans/demo.md`: 0.7.2 reported
  0 errors, exit 0; 0.7.3 reports E15, exit 1. Removing `plans/` returns exit 0.
- `SKILL.md`: the rule table gains "one folder per request, inside `flow-trail/`" and is now six.

### Changed

- `SKILL.md`: step 2 names the lane instead of assuming `doing/`. Work not started is a `backlog/`
  page and the page is the whole plan; work that starts in this session is a `doing/` card.
- `SKILL.md`: the front-matter description now says one folder, no `plans/`.
- `SKILL.md`: "Where things go" gains the row it was missing: a request with no card yet.
- `README.md`: the plan row and the three-line reply say the same.
- `SKILL.md`: the Outcome table header fits the 100-byte cap; `template-lint.sh` failed on it at
  0.7.2 and still failed with one line shifted by this release.

## 0.7.2 — 2026-11-27

The checker could say `ok` to a row it had not read. A pipe inside an Outcome cell is written
`\|`, and the split ran before the escape was decoded, so a piped Command cut the Verify column
in two: the old script printed `ok` while running `tr -d " " | [ … ]`, an assertion that exits 0
by accident. The walk started at `done/`, so a `planned` row in an open card was never seen, and a
closed card still holding an unmeasured number passed as long as its Verify said `manual`.

### Changed

- `scripts/verify-outcome.sh`: decodes `\|` before the column split, restores it after, so a piped
  Command stays one cell.
- `scripts/verify-outcome.sh`: walks `doing/` and `done/`. A `planned` After is `plan` in an open
  card and `DRIFT` in a closed one; the summary line counts it.
- `SKILL.md`: the Outcome template says `planned` is read by the script, and a Verify asserts the
  behaviour the row added, never a total.

## 0.7.1 — 2026-11-19

The one command 0.7.0 opens with pointed at a branch this repository does not have. The paste URL
said `main`, the default is `master`, so the first thing a new reader runs returned 404 — and the
README for 0.7.0 was published with it.

### Changed

- README, `docs/install.md`, `docs/upgrade.md`: the bootstrap URL names `HEAD`, which resolves to
  whatever the default branch is called.
- `scripts/bootstrap.sh`: `--main` asks the remote for its default branch with `ls-remote --symref`
  instead of assuming `main`, and stops with a message when it cannot read one.

## 0.7.0 — 2026-11-19

An upgrade was the one path with no page, and the one command that could not be checked.
Measured on 0.1.2 → 0.6.1: `npx skills update` replaced twenty files and printed
`✓ All project skills are up to date`, which is the four lines it prints when there is
nothing to do. The installer answered `another copy; rm -r … to relink here`, naming
neither version, and a card written before 0.4.0 failed the linter under a code with no
release attached. Install and upgrade are now one pasted command: it asks the remote for
its newest tag, moves only the owner this repository actually has, and ends on the
version it read back from the manifest.

### Added

- `scripts/bootstrap.sh`: one command for install and upgrade. It asks the remote for its newest
  tag, reads the version on disk, moves only the owner it finds (`npx skills update` for a copy,
  a forced checkout plus `install.sh` for a link), then prints the version read back from the
  manifest. `--dry-run`, `--main`, and a refusal to move backwards from a checkout ahead of the
  newest tag.
- `docs/upgrade.md`: which release is installed, the two owners and the command that moves each,
  the four lines `npx skills update` prints whether or not it worked, and one row per release for
  what a card had to gain. It opens with the paste for an agent, and keeps the typed commands as
  the second route.
- `install.sh --relink`: replaces a copy in a harness folder when its `SKILL.md` says
  `name: flow-trail`. It is the upgrade command for the installer route and the only step here
  that deletes anything.
- `install.sh` prints a `project` line when `<repo>/.agents/skills/flow-trail` is not the version
  being installed: that is the copy `npx skills` writes, and a harness reads it instead of the link.
- `install.sh` names the release behind a stale board: `cards` for a card older than 0.2.1 or 0.4.0,
  `board` for a folder note with no `usage.md` row.
- Lint W6: a card exists and `usage.md` does not.

### Changed

- `README.md` and `docs/install.md` open with one paste for install and upgrade both:
  `bootstrap.sh` fetched from the default branch, so the logic that decides the version is never
  an old copy of itself. The typed two commands stay as the second route.
- `install.sh` prints the version it installs, and the version of every copy it leaves alone.
  `(another copy; rm -r … to relink here)` named neither side.
- E8, E13 and E14 append the release that added the rule, so an error reads as a migration step
  rather than a code.
- W5 no longer reports silence it cannot see: with no `usage.md`, a missing row is missing data.
- `SKILL.md` creates `usage.md` with the first card, and names a board without one as pre-0.3.0.
- `docs/install.md`: the scripts are not under `~/.flow-trail` for the `npx skills` route, the
  folder note is reported rather than rewritten, and `usage.md` joins the table it was missing from.

## 0.6.1 — 2026-11-19

One sentence, in the paragraph the whole page is built around. It said a falsified finding was "the
moment a claim stopped costing anyone anything", which reads as "became worthless". It now says the
claim stopped being able to waste an afternoon, which is what happens.

### Changed

- README, the `falsified` bullet: same idea, in words that cannot be read backwards.

## 0.6.0 — 2026-11-19

The proof was in the docs, written for someone who already cared. The README now leads with it, in
words that do not require knowing what `falsified` means.

### Added

- `docs/life.svg`: one finding, four rows, six weeks — written, applied, falsified, retired. The
  third stop is the one people misread, and the caption says why.
- README "How you know it is working": two commands, a four-row plain-language key for the usage
  table, and three habits for the agent reading the page.
- FAQ: what `falsified` means, why a table of zeros is normal for two weeks, how long until it pays
  for itself, and why a finding ever gets deleted.

### Changed

- README opens with the problem, and concedes its size: "a smaller problem than most tools claim
  to". The board's mechanics moved below the evidence rather than above it.
- The FAQ link states no count any more. It had drifted twice.


## 0.5.0 — 2026-11-19

The usage table had no denominator, so a zero could be read as "this does not work" when it meant
"nobody has been in that part of the code". The denominator was already in the cards.

### Added

- `area` column: commits touching the files a card cites, since the card was written. The citations
  name the files, so the denominator costs nothing to collect and needs no instrumentation.
- `flow-trail-stats.sh` reads a zero in two ways: no commits in the neighbourhood ("nothing was
  available to retrieve"), or commits but no rows ("the chance existed; the recording did not
  happen"). The two need different fixes and used to look identical.
- `docs/evals.md` "The denominator is a proxy": a finding can be used outside the files it cites,
  so `area 0` with `used 2/2` is possible and is not a contradiction.

### Changed

- The empty state names the one number that is already true on day one: the record can re-prove
  itself with `--verify`, even before anything has been reused.


## 0.4.0 — 2026-11-19

Three objections, one of them fatal to the old template: a finding that restates the code is a cache
that can only lie, and nothing stopped one from being written.

### Added

- `Not in the code because` on every finding: the admission test. If a grep in this repo rebuilds
  the claim, the finding must be deleted, not written. Lint E13 counts it per entry.
- `Check` or `Dies when` on every finding, exactly one: a command that exits non-zero when the claim
  stops holding, or the event that makes it false. A claim nobody can notice going false is a
  liability. Lint E14 counts it.
- `docs/evals.md` "What earns a place": landmine, judgement, why-not, restatement — the last two
  do not belong in findings, and the restatement class makes people stop trusting the folder.
- `docs/evals.md` "The maintenance budget": one write, two command-triggered deletions, no review
  cadence.

### Changed

- Template 3 fields are now Saw / Means / Cost if unknown / Not in the code because / Cited by /
  Check-or-Dies-when / Status.
- Every finding in the reference card and the example board was rewritten against the new test; two
  of them passed only by being explicit about what they are not.

### Removed

- The idea that a finding can be "just evidence". Evidence that the repository already holds is a
  copy, and a copy has one behaviour: it goes stale.


## 0.3.1 — 2026-11-19

One label, corrected. The footer said "of N with a citation", and N was every finding, cited or
not — a label naming a different set than it counts is the defect this release line is about.

### Changed

- `flow-trail-stats.sh` prints "N of M finding(s) used at least once".

## 0.3.0 — 2026-11-19

`stats.sh` measured the card. Nothing measured the later task that read it. A log now records that
event, and the skill asks for it at the three moments it can still happen.

### Added

- `flow-trail/usage.md`: append-only, one row per event. Two kinds only — `applied` (a finding
  changed what was done) and `falsified` (it was no longer true when someone relied on it). `via`
  records `grep`, `hook`, `readme` or `memory`: which surface actually delivers a finding.
- `scripts/flow-trail-usage.sh` with `--add`, `--check` and `--init`. `--add` refuses a row with no
  ref, a finding the card does not have, or an empty description.
- `docs/evals.md`: the four numbers, the silence triage, the canary — one deliberately wrong
  finding, so a quiet log can be told from a working one — and the monthly audit.
- Lint E12 resolves every usage ref: a `commit:` must exist, a `test:` must exist. W5 warns when a
  closed card has findings and no event after `FLOW_TRAIL_SILENT_DAYS` (default 30).
- `flow-trail-stats.sh` grows a usage table under the card table: findings used, applied, falsified,
  first use, via — plus the list of findings nothing has used.
- `session-start.sh` prints the `--add` command under the closed-card line. The instruction that
  decays fastest is the one nobody repeats.

### Changed

- `progress.md` session notes gain `- Used: <card F#> — <what changed>`, and the close checklist
  asks whether an earlier card was used. Both exist so the row is written while the session still
  knows what happened, not reconstructed a week later.
- `install.sh` creates `usage.md` with the board.
- Lint is seventeen checks: twelve errors, five warnings.

## 0.2.3 — 2026-11-18

The reference card still cited `session.js:5` in its `Enforced by` column, which is the same rot in
the column next door. Same anchor, no line numbers.

### Changed

- `examples/login-refactor`: five `Enforced by` cells name a string instead of a line. The rule is
  not extended to that column on purpose — it may name a section or a function
  (`## Contract 1–2`, `upstreamFailure()`), so a checker there would need exceptions, and a rule
  with exceptions is the ceremony this skill deletes.

## 0.2.2 — 2026-11-18

A citation that names a line number is false after the next commit above it, and no check could say
whether it moved or died. A citation now names a string, and the linter greps it.

### Added

- `Cited by` takes `path :: a string that must still be in that file` instead of `path:line`. Lint
  check E11 resolves every citation: a missing file, or a string that is gone, is an error.
- A citation written as `path:line` still parses and warns (W4) — nothing can check it, and a
  warning is the honest signal.
- `scripts/flow-trail-stats.sh`: one row per card — edited, findings, cited, Outcome rows, how
  many carry a `Verify` assertion, manual, lines — then one line of totals. Read-only. `--verify`
  adds an `ok/drift` column and runs the recorded commands; `--brief` is the line the hook shows.
- FAQ: why a line number is the wrong address, and how to tell whether anyone uses the board.

### Changed

- `session-start.sh` delegates its closed-card line to `flow-trail-stats.sh --brief`, so the hook
  and the table agree on which cards count as recent. The inline loop stays as a fallback.
- `verify-outcome.sh` runs recorded commands from the project root (`dirname <root>`) rather than
  from the reader's working directory. Running a board from a parent folder used to turn every
  `cd app && …` row into a DRIFT.
- Lint is fifteen checks: eleven errors, four warnings.

## 0.2.1 — 2026-11-18

Findings were logs. Twenty rows saying the suite passed 128 times, and the one entry that mattered
last. A finding is now numbered, priced, and cited.

### Added

- `## Outcome` takes an optional fifth column, `Verify`: one assertion that exits 0 while the After
  value is still true. `verify-outcome.sh` runs it and reports `ok` or `DRIFT`.
- Three linter checks: every findings heading is `## F<n> —` (`## Reference` and `## Receipts`
  allowed); each `F` entry carries `Cost if unknown` and `Cited by`; a closed README never points at
  `progress.md`.
- `session-start.sh` names the three most recently closed cards. Before this, a `done/` card had no
  automatic surface at all — the `doing/` loop skips it, so an agent only found the archive by
  grepping for something it did not know existed.

### Changed

- Template 3 is findings-first: `F1..Fn`, ordered by cost to the reader, not by date. Each has
  Saw / Means / Cost if unknown / Cited by / Status, then optional `## Reference`, `## Receipts`.
- `verify-outcome.sh` separates strict from loose. A row without a `Verify` cell is `LOOSE`: the
  recorded text only has to appear in the output, so prose never matches and never fails the run.
  The previous version reported 12 of 12 rows as drifted on a healthy card, which teaches people to
  ignore a checker — that is worse than having none.
- `verify-outcome.sh` accepts `manual` in the `Verify` cell for a check that needs a deployed stage
  or a secret, and skips it rather than failing on every run.
- The `Outcome` template requires the command alone in the Command cell. An Arrow-and-expected-value
  form (`grep … → 1`) is what `bash -c` cannot run, and is what made two rows exit 2.
- `docs/files.svg`, `docs/how-it-works.md` and `docs/faq.md` show the numbered structure.

### Removed

- `## Measurements` as a findings heading, and with it the template's licence to keep a progress bar
  after the progress is gone. Those rows are `## Receipts` now, or deleted.

## 0.2.0 — 2026-11-18

One paste at the agent, and the installer writes what a user used to configure by hand.

### Added

- `scripts/install.sh`: links the skill into every harness folder this machine has, appends the
  `AGENTS.md` pointer, adds the ignore lines, creates `flow-trail/`. Idempotent, `--dry-run`.
- `docs/install.md` opens with a paste block for an agent; `npx skills add` drops to the last
  section, as the older route.

### Changed

- README puts Get started above "Is it for you", and the install is one paste instead of a CLI
  plus a per-harness caveat.
- `docs/install.md`: twelve per-harness sections become two tables, the folder each reads and what
  is left to the user.
- `SKILL.md` "First card in a repository" writes only what the installer did not.

### Removed

- The "WorkBuddy and editors that read only `AGENTS.md` need one more step" caveat: the installer
  writes the link and the pointer.

## 0.1.2 — 2026-11-17

Installed is not loaded. A session that never names the board gets an answer, not a card.

### Added

- Install section "Then give it a way in": the pointer, the hook, and what happens with neither.
- FAQ entry "Installed, and no card appeared?", with `ls flow-trail/` as the test.

### Changed

- README says the install does not make the board get used, and the first session needs a way in.
- The WorkBuddy section links at user level: that is the folder the app lists.

## 0.1.1 — 2026-11-09

Install routes and the places it runs, from the first week.

### Added

- FAQ section "Where it runs": Windows needs WSL or Git Bash; a folder outside git loses
  `git log --follow`.
- WorkBuddy and CodeBuddy install steps, with the symlink `npx skills add` does not create.
- Two checks that tell a wired session-start hook did not fire.

### Changed

- `docs/install.md` names `npx skills add` as the one route run end to end.
- README states the measurement was on Claude Code, and that the history starts at extraction.
- `references/design-notes.md` trimmed; `SKILL.md` no longer lists it among the files.

## 0.1.0 — 2026-11-09

First release.

- The design was exercised for several months before publication.
- Tested twice by handing it to an agent that had never seen it.

### Added

- Three columns, each a directory: `backlog/`, `doing/`, `done/`.
- A card is a folder of one to three markdown files; a move is `git mv`.
- `progress.md` is deleted at close, after what it holds moves into the other two files.
- Every `## Decisions` row names the option that was rejected.
- Every `## Measurements` row carries the command that produces the number.
- `SKILL.md` is the whole product. No plugin is needed to read it.
- Five scripts: the card linter, the prose check, the template check, a session-start
  hook, and `verify-outcome.sh` for the Outcome commands of closed cards.
- Four install routes: `npx skills add`, a Claude Code plugin, an `AGENTS.md` pointer,
  and a clone with a symlink.
- `examples/login-refactor` is a board with one card per column, taken from a real run.

### Removed

- The `## Docs` checklist, the `rewrites` counter, the legacy `*-rollout.md` path.
- All three were specific to one repository's history.
