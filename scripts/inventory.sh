#!/usr/bin/env bash
# inventory.sh — read-only repo inventory for audit scouting.
#
# Usage: ./inventory.sh <repo-path> [in-scope-glob ...]
#
# Prints: total files, lines of code by extension, the largest files, and
# (if globs are given) the in-scope file list. READ-ONLY: it never writes to
# the target repo and never executes target code. Run it against a shallow
# clone at a pinned commit, not against a live checkout you care about.
#
# Example:
#   ./inventory.sh /tmp/target-repo "*.sol" "src/**/*.rs"
set -euo pipefail

REPO="${1:-}"
if [ -z "$REPO" ] || [ ! -d "$REPO" ]; then
  echo "usage: $0 <repo-path> [in-scope-glob ...]" >&2
  exit 1
fi

cd "$REPO"

echo "== repo =="
git rev-parse HEAD 2>/dev/null | sed 's/^/commit: /' || echo "commit: (not a git repo)"
echo "path: $REPO"
echo

echo "== files by extension (top 15) =="
find . -type f \
  -not -path './.git/*' \
  -not -path './node_modules/*' \
  -not -path './out/*' \
  -not -path './target/*' \
  -not -path './.cache/*' \
  -printf '%f\n' \
  | sed 's/.*\.//' | sort | uniq -c | sort -rn | head -15
echo

echo "== lines of code by extension (top 15) =="
for ext in sol rs ts js py go cairo move; do
  count=$(find . -type f -name "*.$ext" \
    -not -path './.git/*' \
    -not -path './node_modules/*' \
    -not -path './out/*' \
    -not -path './target/*' \
    -exec cat {} + 2>/dev/null | wc -l)
  files=$(find . -type f -name "*.$ext" \
    -not -path './.git/*' \
    -not -path './node_modules/*' \
    -not -path './out/*' \
    -not -path './target/*' | wc -l)
  if [ "$files" -gt 0 ]; then
    printf '%-6s %6d files %8d lines\n' ".$ext" "$files" "$count"
  fi
done
echo

echo "== largest source files (top 20) =="
find . -type f \( -name '*.sol' -o -name '*.rs' -o -name '*.ts' -o -name '*.py' -o -name '*.go' -o -name '*.cairo' -o -name '*.move' \) \
  -not -path './.git/*' \
  -not -path './node_modules/*' \
  -not -path './out/*' \
  -not -path './target/*' \
  -exec wc -l {} + 2>/dev/null | sort -rn | head -20
echo

shift
if [ "$#" -gt 0 ]; then
  echo "== in-scope files =="
  for glob in "$@"; do
    echo "-- glob: $glob"
    find . -type f -path "./$glob" \
      -not -path './.git/*' \
      -not -path './node_modules/*' | sort
  done
fi
