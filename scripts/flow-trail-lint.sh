#!/usr/bin/env bash
# flow-trail lint — twenty-five checks over a flow-trail/ root.
#
#   bash flow-trail-lint.sh [root]      # default: flow-trail
#
# It reports; it gates nothing. Exit 0 when no errors.
# Every rule here is a grep or a test -f. A rule that cannot be written as one
# was deleted rather than tooled — see references/design-notes.md.

set -uo pipefail

ROOT="${1:-flow-trail}"
SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
SILENT_DAYS="${FLOW_TRAIL_SILENT_DAYS:-30}"
HEADINGS=("## Outcome" "## Contract" "## Decisions" "## Lessons" "## Residual" "## Where the proof lives")
LINE_CAP=120
FINDINGS_CAP=200

errors=0
warnings=0

# A lint line a reader cannot act on is a line they skip. Each `-> fix: ...` here is
# the next action for the first mistake a new board makes, not a restatement of it.
err() { printf 'error   %s\n' "$*"; errors=$((errors + 1)); }
warn() { printf 'warning %s\n' "$*"; warnings=$((warnings + 1)); }
fix() { printf '          -> fix: %s\n' "$*"; }

if [ ! -d "$ROOT" ]; then
  printf '%s/ not found — nothing to check\n' "$ROOT"
  exit 0
fi

# Existing cards carry the six headings; check that one file has all of them.
has_six_headings() {
  local file="$1" missing=""
  for h in "${HEADINGS[@]}"; do
    grep -qF "$h" "$file" || missing="$missing [$h]"
  done
  [ -z "$missing" ] || { printf '%s' "$missing"; return 1; }
  return 0
}

# Findings are findings: F-numbered, each with what it costs and what cites it.
# A section called "Measurements" is a receipt, and receipts belong under ## Receipts.
check_findings() {
  local dir="$1" f="$1/findings.md" bad nf nc ncite
  [ -f "$f" ] || return 0
  bad=$(grep -E '^## ' "$f" | grep -vE '^## F[0-9]+ — |^## Reference|^## Receipts' | head -1)
  [ -z "$bad" ] ||
    err "E8 findings heading is not '## F<n> — ' / Reference / Receipts: $dir -> $bad (renamed in 0.2.1)"
  nf=$(grep -cE '^## F[0-9]+ — ' "$f" || true)
  nc=$(grep -c '\*\*Cost if unknown\*\*' "$f" || true)
  ncite=$(grep -c '\*\*Cited by\*\*' "$f" || true)
  [ "$nc" -eq "$nf" ] || err "E9 $nf finding(s) but $nc 'Cost if unknown' line(s): $dir"
  [ "$ncite" -eq "$nf" ] || err "E9 $nf finding(s) but $ncite 'Cited by' line(s): $dir"

  # The admission test: if the repository can rebuild the claim, the finding is a
  # cache of the code and can only go stale.
  nwhy=$(grep -c '\*\*Not in the code because\*\*' "$f" || true)
  [ "$nwhy" -eq "$nf" ] ||
    err "E13 $nf finding(s) but $nwhy 'Not in the code because' line(s): $dir (added in 0.4.0)"

  # A claim nobody can notice going false is a liability, not evidence.
  nrot=$(grep -cE '^- \*\*(Check|Dies when)\*\*' "$f" || true)
  [ "$nrot" -eq "$nf" ] ||
    err "E14 $nf finding(s) but $nrot 'Check' or 'Dies when' line(s): $dir (added in 0.4.0)"
}

# A citation is `path :: string that must still be there`. A line number is not
# checkable: it is false after the next commit above it, and no grep can say
# whether it moved or died. This resolves the needle instead.
check_citations() {
  local dir="$1" f="$1/findings.md" proj target cpath cneedle ref line
  [ -f "$f" ] || return 0
  proj=$(dirname "$ROOT")
  while IFS= read -r line; do
    case "$line" in *'**Cited by**'*) ;; *) continue ;; esac
    while IFS= read -r ref; do
      [ -n "$ref" ] || continue
      case "$ref" in
        *nothing\ yet* | *http*) continue ;;
        *' :: '*)
          cpath="${ref%% :: *}"
          cneedle="${ref#* :: }"
          # A bare README.md means this card's own README, not the project's.
          if [ "$cpath" = "README.md" ]; then
            target="$dir/README.md"
          else
            target="$proj/$cpath"
          fi
          if [ ! -f "$target" ]; then
            err "E11 cited file does not exist: $dir -> $cpath"
          elif ! grep -qF -- "$cneedle" "$target"; then
            err "E11 citation rotted: $dir -> $cpath :: $cneedle"
          fi
          ;;
        *:[0-9]*)
          warn "W4 citation carries a line number, which rots: $dir -> $ref" ;;
        */* | *.*)
          # A bare path: the file is all that can be checked without a needle.
          [ -f "$proj/$ref" ] || err "E11 cited file does not exist: $dir -> $ref" ;;
      esac
    done < <(printf '%s\n' "$line" | grep -o '`[^`]*`' | tr -d '`')
  done < "$f"
}

# Checkpoints: a problem is evidence plus a route, and a routed row reaches its target
# phase's plan. Only cards that carry ## Checkpoints are checked.
trim() {
  local s="$1"
  s="${s#"${s%%[![:space:]]*}"}"
  s="${s%"${s##*[![:space:]]}"}"
  printf '%s' "$s"
}

phase_ids() {
  awk '
    /^[[:space:]]*- \{ id: / {
      line = $0
      sub(/^[[:space:]]*- \{ id:[[:space:]]*/, "", line)
      sub(/[,}].*$/, "", line)
      gsub(/[[:space:]]/, "", line)
      printf "%s ", line
    }
  ' "$1"
}

next_phase() {
  local ids="$1" found="$2" hit=0 id
  for id in $ids; do
    if [ "$hit" = 1 ]; then printf '%s' "$id"; return 0; fi
    [ "$id" = "$found" ] && hit=1
  done
  return 1
}

in_ids() {
  case " $1 " in *" $2 "*) return 0 ;; *) return 1 ;; esac
}

check_checkpoints() {
  local dir="$1" p="$1/progress.md" ids row parsed n rest
  local id found problem evidence route adapted after target plan_target reason
  local seen="" _p _t
  [ -f "$p" ] || return 0
  grep -q '^## Checkpoints' "$p" || return 0
  ids=$(phase_ids "$p")
  while IFS= read -r row; do
    [ -n "$row" ] || continue
    # Split on `|`, except an escaped `\|`, which is a literal pipe in a cell.
    parsed=$(printf '%s' "$row" | awk '
      {
        line = $0
        gsub(/\\[|]/, "\001", line)
        n = split(line, a, "|")
        out = n
        for (i = 2; i <= n - 1; i++) {
          gsub("\001", "|", a[i])
          gsub(/\t/, " ", a[i])
          out = out "\037" a[i]
        }
        print out
      }')
    n="${parsed%%$'\037'*}"
    [ "$n" -eq 9 ] || {
      err "E16 checkpoint row needs 7 cells: $dir -> $row"
      fix "write the row as | ID | Found in | Problem | Evidence | Route | Adapted in | Evidence after |"
      continue
    }
    rest="${parsed#*$'\037'}"
    IFS=$'\037' read -r id found problem evidence route adapted after <<< "$rest"
    id=$(trim "$id"); found=$(trim "$found"); problem=$(trim "$problem")
    evidence=$(trim "$evidence"); route=$(trim "$route")
    adapted=$(trim "$adapted"); after=$(trim "$after")
    [ "$id" = "ID" ] && continue
    case "$id" in ---*) continue ;; esac
    if ! [[ "$id" =~ ^P[0-9]+-(a?[0-9]+|none)$ ]]; then
      err "E16 checkpoint ID is not P<n>-<k>: $dir -> $id"
      fix "write the ID as P<phase>-<n>, e.g. P3-1 (attempt rows P3-a1, clean rows P3-none)"
      continue
    fi
    if [ "$id" = "P" ]; then :; fi
    if [[ "$id" =~ ^P[0-9]+-none$ && "$route" != "none" ]]; then
      err "E16 checkpoint $id must use route none: $dir -> $route"
      fix "write the route as: none"
    fi
    if [[ "$id" != *-none && "$route" == "none" ]]; then
      err "E16 checkpoint route none needs an ID ending -none: $dir -> $id"
      fix "write the ID as P<phase>-none"
    fi
    case " $seen " in *" $id "*) err "E16 duplicate checkpoint ID: $dir -> $id"; fix "renumber the second row, e.g. ${id%-*}-$(( ${id##*-} + 1 ))"; continue ;; esac
    seen="$seen $id"
    in_ids "$ids" "$found" ||
      { err "E16 checkpoint Found in is not a phase: $dir -> $id ($found)"; fix "use one of the phases in the front matter, e.g. ${ids%% *}"; }
    [ -n "$problem" ] && [ -n "$evidence" ] && [ -n "$route" ] ||
      { err "E16 checkpoint row is missing problem, evidence or route: $dir -> $id"; fix "fill all three: what is wrong, the command and its output, and how it is routed"; }
    target=""
    plan_target=""
    case "$route" in
      next)
        target=$(next_phase "$ids" "$found") ||
          { err "E16 checkpoint 'next' has no following phase: $dir -> $id"; fix "use fixed in Pn or dropped: <why> — there is no phase after $found"; target=""; }
        plan_target="$target" ;;
      fixed\ in\ P*)
        target="${route#fixed in }"; in_ids "$ids" "$target" ||
          { err "E16 checkpoint fixed-in phase does not exist: $dir -> $id ($target)"; fix "use one of the phases in the front matter, e.g. $found"; } ;;
      carried\ to\ P*)
        target="${route#carried to }"; in_ids "$ids" "$target" ||
          { err "E16 checkpoint carried-to phase does not exist: $dir -> $id ($target)"; fix "use one of the phases in the front matter, e.g. $found"; }
        plan_target="$target" ;;
      dropped)
        err "E16 checkpoint dropped route needs a reason: $dir -> $id"
        fix "write the route as: dropped: <why — the decision, or what replaced it>" ;;
      dropped:*)
        reason=$(trim "${route#dropped:}")
        [ -n "$reason" ] || { err "E16 checkpoint dropped route needs a reason: $dir -> $id"; fix "write the route as: dropped: <why — the decision, or what replaced it>"; } ;;
      attempted:*)
        reason=$(trim "${route#attempted:}")
        [ -n "$reason" ] || { err "E16 checkpoint attempted route needs a reason: $dir -> $id"; fix "write the route as: attempted: <what was tried and why it was abandoned>"; }
        target="" ;;
      attempted)
        err "E16 checkpoint attempted route needs a reason: $dir -> $id"
        fix "write the route as: attempted: <what was tried and why it was abandoned>" ;;
      none)
        target="" ;;
      *)
        err "E16 checkpoint route is not next/fixed/carried/dropped/attempted/none: $dir -> $id ($route)"
        fix "use next, fixed in Pn, carried to Pm, dropped: <why>, attempted: <why>, or none" ;;
    esac
    if { [ -n "$adapted" ] && [ -z "$after" ]; } ||
       { [ -z "$adapted" ] && [ -n "$after" ]; }; then
      err "E16 checkpoint Adapted in and Evidence after are filled together: $dir -> $id"
      fix "fill both after the target phase lands, or leave both empty until then"
    fi
    if [ -n "$adapted" ]; then
      in_ids "$ids" "$adapted" ||
        { err "E16 checkpoint Adapted in is not a phase: $dir -> $id ($adapted)"; fix "put the phase ID alone in the cell, e.g. ${target:-P3}, and move any note into Problem or Evidence after"; }
      if [ -n "$target" ] && [ "$adapted" != "$target" ]; then
        err "E16 checkpoint Adapted in $adapted does not match the route target $target: $dir -> $id"
        fix "set Adapted in to $target, the phase the route names"
      fi
    fi
    if [ -n "$plan_target" ]; then
      if ! awk -v id="$plan_target" '
        $0 ~ "^### " id "([^A-Za-z0-9]|$)" { f = 1; next }
        /^### / { f = 0 }
        /^## / { f = 0 }
        f' "$p" | grep -qF -- "$id"; then
        err "E17 checkpoint $id is routed to $plan_target but $plan_target's plan does not name it: $dir"
        fix "name $id in the $plan_target section: a checklist item or the goal line"
      fi
    fi
    if [ -n "$target" ] && { [ -z "$adapted" ] || [ -z "$after" ]; }; then
      if grep -qE "^[[:space:]]*- \{ id: ${target},.*verified:[[:space:]]*[\"']?\[x\]" "$p"; then
        err "E18 checkpoint $id is still open after $target was verified: $dir"
        fix "fill Adapted in and Evidence after from the re-measurement, or change the route"
      fi
    fi
  done < <(awk '/^## Checkpoints/{f=1;next} /^## /{f=0} f' "$p" | grep -E '^\|')
}

# --- doing: README + progress ----------------------------------------------
while IFS= read -r dir; do
  if [ ! -f "$dir/README.md" ]; then
    err "E1 card in doing has no README.md: $dir"
    fix "write it from SKILL.md template 2, or a card with no README is not a card"
  fi
  if [ ! -f "$dir/progress.md" ]; then
    err "E1 card in doing has no progress.md: $dir"
    fix "write it from SKILL.md template 1 — the file is what makes a folder a ticket"
  fi
  check_findings "$dir"
  check_citations "$dir"
  check_checkpoints "$dir"
done < <(find "$ROOT/doing" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | sort)

# --- backlog: one page, no state -------------------------------------------
while IFS= read -r dir; do
  [ -f "$dir/README.md" ] || err "E7 card in backlog has no README.md: $dir"
  for stale in progress.md findings.md; do
    [ -e "$dir/$stale" ] && err "E7 card in backlog holds $stale: $dir"
  done
done < <(find "$ROOT/backlog" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | sort)

# --- done: README only -----------------------------------------------------
while IFS= read -r dir; do
  [ -f "$dir/README.md" ] || { err "E2 closed card has no README.md: $dir"; continue; }
  [ -f "$dir/progress.md" ] && err "E2 closed card still holds progress.md: $dir"
  for stale in "$dir"/*-rollout.md "$dir"/plan.md; do
    [ -e "$stale" ] && err "E2 closed card still holds $(basename "$stale"): $dir"
  done
  if ! out=$(has_six_headings "$dir/README.md"); then
    err "E3 closed README is missing headings: $dir ->$out"
  fi
  if grep -qE '^[[:space:]]*- \[[ x~v!-]\]' "$dir/README.md"; then
    err "E4 closed README carries a checkbox: $dir"
  fi
  lines=$(wc -l < "$dir/README.md" | tr -d ' ')
  [ "$lines" -gt "$LINE_CAP" ] && warn "W1 closed README is $lines lines (cap $LINE_CAP): $dir"
  if [ -f "$dir/findings.md" ]; then
    grep -qF 'findings.md' "$dir/README.md" ||
      err "E6 closed card has findings.md but its README never links it: $dir"
    flines=$(wc -l < "$dir/findings.md" | tr -d ' ')
    [ "$flines" -gt "$FINDINGS_CAP" ] &&
      warn "W2 findings.md is $flines lines (cap $FINDINGS_CAP): $dir"
  fi
  check_findings "$dir"
  check_citations "$dir"
  # progress.md is deleted at close, so a pointer to it enforces nothing.
  if grep -q 'progress\.md' "$dir/README.md"; then
    err "E10 closed README points at progress.md, which no longer exists: $dir"
  fi
done < <(find "$ROOT/done" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | sort)

# --- skips: a skip is a decision and carries four cells ---------------------
if [ -f "$ROOT/skips.md" ]; then
  while IFS= read -r row; do
    cells=$(printf '%s' "$row" | awk -F'|' '{print NF-2}')
    [ "$cells" -lt 4 ] && err "E5 skip row has $cells cells, needs 4: $row"
  done < <(grep -E '^\|[^|]+\|' "$ROOT/skips.md" | grep -vE '^\|[[:space:]]*-+' | grep -vF '| Date |')
fi

# --- usage: a row is an event only if its ref resolves ----------------------
if [ -f "$ROOT/usage.md" ] && [ -x "$SCRIPT_DIR/flow-trail-usage.sh" ]; then
  while IFS= read -r bad; do
    [ -n "$bad" ] && err "E12 usage $bad"
  done < <(bash "$SCRIPT_DIR/flow-trail-usage.sh" --check "$ROOT" 2>/dev/null)
fi

# The log arrived in 0.3.0, beside the columns. A board with cards and no log was
# written before that, or by hand: either way the silence below is missing data,
# not evidence, and the count of unused findings would be a guess dressed as one.
if [ ! -f "$ROOT/usage.md" ] &&
   [ -n "$(find "$ROOT/backlog" "$ROOT/doing" "$ROOT/done" -mindepth 1 -maxdepth 1 -type d \
     2>/dev/null | head -1)" ]; then
  warn "W6 a card exists and usage.md does not (added in 0.3.0): create it from template 6"
  fix "bash \"$SCRIPT_DIR/flow-trail-usage.sh\" --init \"$ROOT\""
fi

# Silence is the third state, and after a month it is worth a prompt: a card
# nobody has used may be dead weight, or may be unfindable. The two need
# different fixes, so the warning names the card rather than guessing.
days_since() {
  if ts=$(date -d "$1" +%s 2>/dev/null); then :
  elif ts=$(date -j -f "%Y-%m-%d" "$1" +%s 2>/dev/null); then :
  else return 1; fi
  echo $(( ($(date +%s) - ts) / 86400 ))
}

while IFS= read -r dir; do
  [ -f "$dir/findings.md" ] || continue
  [ -f "$ROOT/usage.md" ] || continue
  finds=$(grep -cE '^## F[0-9]+ — ' "$dir/findings.md" || true)
  [ "$finds" -gt 0 ] || continue
  name=$(basename "$dir")
  used=0
  [ -f "$ROOT/usage.md" ] && used=$(grep -cE "^\| [0-9-]+ \| $name \|" "$ROOT/usage.md" 2>/dev/null || true)
  [ "$used" -gt 0 ] && continue
  last=$(git -C "$(dirname "$ROOT")" log -1 --format=%cs -- "$dir" 2>/dev/null || true)
  [ -n "$last" ] || continue
  age=$(days_since "$last") || continue
  [ "$age" -ge "$SILENT_DAYS" ] &&
    warn "W5 no usage event in ${age}d, $finds finding(s) unused: $name — dead weight or unfindable?"
done < <(find "$ROOT/done" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | sort)

# --- one card in flight -----------------------------------------------------
doing=$(find "$ROOT/doing" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | wc -l | tr -d ' ')
if [ "$doing" -gt 1 ]; then
  warn "W3 doing holds $doing cards; one at a time, say which is current"
  fix "the other one moves back until it starts: git mv flow-trail/doing/<card> flow-trail/backlog/<card>"
fi

# A card in flight with no next action is the failure a new session cannot see.
# Checked here, not in check_findings: it is the one field the resume path reads.
while IFS= read -r p; do
  [ -n "$p" ] || continue
  if ! grep -qE '^next:[[:space:]]*["'\'']?[^"'\''[:space:]]' "$p"; then
    warn "W7 card in flight has no 'next:' line: $p"
    fix "add one line to the front matter: next: \"<Pn> — <the single next action>\""
  fi
  if ! grep -qE '^## Baseline|^\| Metric ' "$p"; then
    warn "W8 card in flight has no Baseline table: $p"
    fix "measure before the first edit and paste the command's output — 'quoted from' does not count"
  fi
done < <(find "$ROOT/doing" -mindepth 2 -maxdepth 2 -name progress.md 2>/dev/null | sort)

# --- one folder per request -------------------------------------------------
# Every check above starts at $ROOT, so a plan written beside the board is
# invisible to all of them. The card is the plan; a second document competes
# with it and outlives nothing.
proj=$(dirname "$ROOT")
while IFS= read -r stray; do
  [ -n "$stray" ] || continue
  err "E15 plan artifact outside the board: ${stray#"$proj"/} — the card is the plan"
done < <(find "$proj" -maxdepth 1 \( -iname plans -o -iname plan.md \) 2>/dev/null
         find "$proj/docs" -maxdepth 1 \( -iname plans -o -iname plan.md \) 2>/dev/null)

printf '\n%d error, %d warning\n' "$errors" "$warnings"
[ "$errors" -eq 0 ]
