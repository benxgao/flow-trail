#!/usr/bin/env bash
# Joins flow-trail to products installed before it: sddio, walk-through.
#
#   bash <this-skill>/scripts/seek-hooks.sh [--dry-run] [project-dir]
#
# install.sh runs it once, after the board exists. Each product found gets one
# declaration, written once and reported as `already` on every later run.
#
# sddio         `.sddio/context/config.json` names flow-trail in `hooks`. The CLI
#               owns that file and replaces it on upgrade, so the declaration is
#               also a line in AGENTS.md: `sddio check` is due at close, and
#               reconciling comes before the next decision, not the next commit.
# walk-through  `walkthrough/journey.md` exists, so a closing card owes a review.
#               The edge goes into flow-trail/README.md between markers.
#
# Idempotent: a second run reports `already` and writes nothing.

set -uo pipefail

DRY=0
ROOT="$PWD"
for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY=1 ;;
    -h|--help) awk 'NR > 1 { if ($0 !~ /^#/) exit; sub(/^# ?/, ""); print }' "$0"; exit 0 ;;
    -*) printf 'unknown flag: %s\n' "$arg" >&2; exit 2 ;;
    *) ROOT="$arg" ;;
  esac
done

ROOT=$(cd "$ROOT" 2>/dev/null && pwd -P) || {
  printf 'no such directory: %s\n' "$ROOT" >&2
  exit 2
}

EDGE_BEGIN='<!-- flow-trail:hooks:begin -->'
EDGE_END='<!-- flow-trail:hooks:end -->'
SDDIO_MARK='`sddio check` is due'
WT_MARK='test:walkthrough/journey.md'

# --- sddio -------------------------------------------------------------------
SDDIO=absent
if [ -f "$ROOT/.sddio/context/config.json" ]; then
  SDDIO="declared in .sddio/context/config.json"
  if [ "$DRY" -eq 0 ] && [ -f "$ROOT/AGENTS.md" ] &&
     ! grep -qF "$SDDIO_MARK" "$ROOT/AGENTS.md" 2>/dev/null; then
    # The CLI owns config.json and rewrites it on upgrade; the sentence a session
    # reads has to sit where that upgrade does not reach.
    printf '\nA closing card is when `sddio check` is due: run it, then reconcile `sddio_docs/`.\n' \
      >> "$ROOT/AGENTS.md"
    SDDIO="$SDDIO, one line in AGENTS.md"
  fi
fi

# --- walk-through ------------------------------------------------------------
WT=absent
WT_EDGE=""
if [ -f "$ROOT/walkthrough/journey.md" ]; then
  WT=found
  if grep -qF "$EDGE_BEGIN" "$ROOT/flow-trail/README.md" 2>/dev/null; then
    WT_EDGE="edge already in flow-trail/README.md"
  elif [ "$DRY" -eq 1 ]; then
    WT_EDGE="would write the edge in flow-trail/README.md"
  else
    {
      [ -s "$ROOT/flow-trail/README.md" ] && printf '\n'
      printf '%s\n' "$EDGE_BEGIN"
      [ "$SDDIO" != "absent" ] && printf '%s\n' \
        '- **sddio** — closed a card? `check`, then reconcile `sddio_docs/` before the next decision.'
      printf '%s\n' \
        '- **walk-through** — closed a card? ask which journey moment this changed,' \
        '  write one line in `walkthrough/journey.md`, and add the review to the card.'
      printf '%s\n' "$EDGE_END"
    } >> "$ROOT/flow-trail/README.md"
    WT_EDGE="edge written in flow-trail/README.md"
  fi
  # One usage row, in the repositories where the handshake was tested: the edge is a
  # declaration, and a session reading it has no event to log until a card closes.
  # A row naming a card this project does not have fails the linter on day one.
  if [ "$DRY" -eq 0 ] && [ -f "$ROOT/flow-trail/done/walkthrough-trigger/findings.md" ] &&
     ! grep -qF "$WT_MARK" "$ROOT/flow-trail/usage.md" 2>/dev/null; then
    printf '| %s | %s | %s | %s | %s | %s | %s |\n' "$(date +%Y-%m-%d)" "walkthrough-trigger" "F3" \
      "applied" "hook" "\`$WT_MARK\`" \
      "flow-trail's install found walk-through, so a closing card now owes a journey review" \
      >> "$ROOT/flow-trail/usage.md"
    WT="$WT, one usage row"
  fi
fi

# Absent is silent: a product that is not here is not a decision to report.
[ "$SDDIO" != "absent" ] && printf 'sddio         %s\n' "$SDDIO"
[ "$WT" != "absent" ] && printf 'walk-through  %s%s\n' "$WT" "${WT_EDGE:+, $WT_EDGE}"
exit 0
