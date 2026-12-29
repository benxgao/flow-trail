#!/usr/bin/env bash
# Reads the checkpoint rows a board's cards carry, one JSON object per row.
#
#   bash checkpoints-report.sh [root]            # JSONL, one object per row
#   bash checkpoints-report.sh --summary [root]  # counts for the same rows
#
# Routes: next, fixed in Pn, carried to Pm, dropped: <why>, attempted: <why>, none.
# A `none` row is also derived from a `P<n> Verify did not cover:` sentence under the table.
#
# Read-only. Rows live in doing/<card>/progress.md, which is deleted at close:
# run this before `git rm flow-trail/doing/<card>/progress.md`.
# A `|` inside a cell is written `\|` in the table and restored here.

set -uo pipefail

ROOT="flow-trail"
MODE=json
for arg in "$@"; do
  case "$arg" in
    --summary) MODE=summary ;;
    -h|--help) awk 'NR > 1 { if ($0 !~ /^#/) exit; sub(/^# ?/, ""); print }' "$0"; exit 0 ;;
    -*) printf 'unknown flag: %s\n' "$arg" >&2; exit 2 ;;
    *) ROOT="$arg" ;;
  esac
done

[ -d "$ROOT" ] || { printf 'no %s/ here — nothing to report\n' "$ROOT"; exit 0; }

PROJECT=$(basename "$(cd "$(dirname "$ROOT")" && pwd -P)")
DATE=$(date +%Y-%m-%d)

rows() {
  local dir card
  for dir in "$ROOT"/doing/*/; do
    [ -f "$dir/progress.md" ] || continue
    card=$(basename "$dir")
    awk -v snap="$DATE" -v project="$PROJECT" -v card="$card" '
      function trim(s) { gsub(/^[ \t\r]+|[ \t\r]+$/, "", s); return s }
      function clean(s) { gsub(/\t/, " ", s); gsub(/\r/, "", s); return s }
      BEGIN { inb = 0; np = 0 }
      !inb && /^[[:space:]]*- \{ id: / {
        line = $0
        sub(/^[[:space:]]*- \{ id:[[:space:]]*/, "", line)
        sub(/[,}].*$/, "", line)
        gsub(/[[:space:]]/, "", line)
        phases[++np] = line
      }
      /^## Checkpoints/ { inb = 1; next }
      inb && /^## / { inb = 0 }
      inb && /^P[0-9]+ Verify did not cover:/ {
        raw = $0
        p = raw; sub(/ Verify did not cover:.*/, "", p)
        if (p !~ /^P/) p = "P?"
        id = p "-none"
        if (!(id in seen_none) && !(id in seen_tbl)) {
          seen_none[id] = 1
          printf "%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n", \
            snap, project, card, id, p, "none", clean(raw), "none", "", "", "", "false", "", clean(raw)
        }
      }
      inb && /^\|/ {
        raw = $0
        line = $0
        gsub(/\\[|]/, "\001", line)
        n = split(line, a, "|")
        first = (n >= 2) ? trim(a[2]) : ""
        if (first == "ID" || first ~ /^[-: ]+$/) next
        if (n != 9) {
          printf "%s\t%s\t%s\t%s\t\t\t\t\t\t\t\tfalse\tneeds 7 cells, got %d\t%s\n",
            snap, project, card, clean(first), n - 2, clean(raw)
          next
        }
        for (i = 2; i <= 8; i++) gsub("\001", "|", a[i])
        id = trim(a[2]); found = trim(a[3]); problem = clean(trim(a[4]))
        seen_tbl[id] = 1
        evidence = clean(trim(a[5])); route = clean(trim(a[6]))
        adapted = clean(trim(a[7])); after = clean(trim(a[8]))
        target = ""
        if (route == "next") {
          hit = 0
          for (i = 1; i <= np; i++) {
            if (hit) { target = phases[i]; break }
            if (phases[i] == found) hit = 1
          }
        } else if (route ~ /^fixed in P/) {
          target = route; sub(/^fixed in /, "", target)
        } else if (route ~ /^carried to P/) {
          target = route; sub(/^carried to /, "", target)
        }
        open = (target != "" && (adapted == "" || after == "")) ? "true" : "false"
        printf "%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t\t\n",
          snap, project, card, id, found, problem, evidence, route, target, adapted, after, open
      }
    ' "$dir/progress.md"
  done
}

if [ "$MODE" = "summary" ]; then
  rows | awk -F'\t' '
    function cls(r) {
      if (r == "next") return "next"
      if (r ~ /^fixed in /) return "fixed"
      if (r ~ /^carried to /) return "carried"
      if (r == "dropped" || r ~ /^dropped:/) return "dropped"
      if (r == "attempted" || r ~ /^attempted:/) return "attempted"
      if (r == "none") return "none"
      return "other"
    }
    {
      if ($13 != "") { malformed++; next }
      card = $3
      if (!(card in seen)) { seen[card] = 1; order[++nc] = card }
      rows[card]++; total++
      by[card, cls($8)]++
      if ($12 == "true") open[card]++
      if ($9 != "" && $10 != "" && $11 != "") adapted[card]++
    }
    END {
      printf "%-26s %5s %5s %5s %7s %7s %9s %4s %5s\n", \
        "card", "rows", "next", "fixed", "carried", "dropped", "attempted", "none", "open"
      printf "%-26s %5s %5s %5s %7s %7s %9s %4s %5s\n", \
        "--------------------------", "-----", "-----", "-----", "-------", "-------", "---------", "----", "-----"
      for (i = 1; i <= nc; i++) {
        c = order[i]
        printf "%-26s %5d %5d %5d %7d %7d %9d %4d %5d\n", c, rows[c] + 0, \
          by[c, "next"] + 0, by[c, "fixed"] + 0, by[c, "carried"] + 0, \
          by[c, "dropped"] + 0, by[c, "attempted"] + 0, by[c, "none"] + 0, open[c] + 0
        tn += by[c, "next"]; tf += by[c, "fixed"]; tc += by[c, "carried"]
        td += by[c, "dropped"]; ta += adapted[c]; to += open[c]
        tx += by[c, "attempted"]; tnn += by[c, "none"]
      }
      printf "%-26s %5d %5d %5d %7d %7d %9d %4d %5d\n", "TOTAL", total + 0, \
        tn + 0, tf + 0, tc + 0, td + 0, tx + 0, tnn + 0, to + 0
      if (malformed > 0) printf "\n%d malformed row(s); JSONL names them\n", malformed
    }'
  exit 0
fi

rows | awk -F'\t' '
  function esc(s) {
    gsub(/\\/, "\\\\", s)
    gsub(/"/, "\\\"", s)
    return s
  }
  {
    printf "{\"snapshot\":\"%s\",\"project\":\"%s\",\"card\":\"%s\",\"id\":\"%s\",\"found_in\":\"%s\",\"problem\":\"%s\",\"evidence\":\"%s\",\"route\":\"%s\",\"target\":\"%s\",\"adapted_in\":\"%s\",\"evidence_after\":\"%s\",\"open\":%s,\"malformed\":\"%s\",\"raw\":\"%s\"}\n",
      esc($1), esc($2), esc($3), esc($4), esc($5), esc($6), esc($7), esc($8), \
      esc($9), esc($10), esc($11), $12, esc($13), esc($14)
  }'
