#!/usr/bin/env bash
# Scan repository files for identifiers before publishing.
#
# Usage:
#   scripts/scrub-check.sh [--staged] [--denylist PATH] [PATH ...]
#
#   --staged          scan staged files only (default: all tracked and untracked files)
#   --denylist PATH   also scan for a private list of identifiers (one term or regex per line)
#                     The path can also be set with the SCRUB_DENYLIST environment variable.
#                     Keep the private denylist OUTSIDE the repository. Never commit it.
#
# Exit codes: 0 = no matches, 1 = matches found, 2 = usage or setup error.
set -uo pipefail

repo_root="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
cd "$repo_root" || exit 2

patterns_file="$repo_root/scripts/scrub-patterns.txt"
allow_file="$repo_root/scripts/scrub-allow.txt"
denylist="${SCRUB_DENYLIST:-}"
staged=0
declare -a paths=()

while [ $# -gt 0 ]; do
  case "$1" in
    --staged) staged=1 ;;
    --denylist) shift; denylist="${1:-}" ;;
    --denylist=*) denylist="${1#--denylist=}" ;;
    -h|--help) sed -n '2,13p' "$0"; exit 0 ;;
    *) paths+=("$1") ;;
  esac
  shift
done

[ -f "$patterns_file" ] || { echo "missing $patterns_file" >&2; exit 2; }
if [ -n "$denylist" ]; then
  [ -f "$denylist" ] || { echo "denylist not found: $denylist" >&2; exit 2; }
  case "$(cd "$(dirname "$denylist")" && pwd)/" in
    "$repo_root"/*) echo "warning: the denylist is inside the repository; keep it outside and never commit it" >&2 ;;
  esac
fi

if [ ${#paths[@]} -eq 0 ]; then
  if [ "$staged" -eq 1 ]; then
    mapfile -t paths < <(git diff --cached --name-only --diff-filter=ACMR)
  else
    mapfile -t paths < <(git ls-files --cached --others --exclude-standard)
  fi
fi

files=()
for p in "${paths[@]}"; do [ -f "$p" ] && files+=("$p"); done
if [ ${#files[@]} -eq 0 ]; then echo "no files to scan"; exit 0; fi

found=0

# Drop hits that match an allowlist regex (reviewed, public, non-identifying).
filter_allowed() {
  if [ -f "$allow_file" ]; then
    grep -vEif <(grep -vE '^[[:space:]]*(#|$)' "$allow_file") || true
  else
    cat
  fi
}

# Generic patterns
while IFS=$'\t' read -r label regex; do
  case "$label" in ''|'#'*) continue ;; esac
  [ -n "$regex" ] || continue
  while IFS= read -r hit; do
    [ -n "$hit" ] || continue
    echo "[$label] $hit"
    found=1
  done < <(grep -nEIo -e "$regex" -- "${files[@]}" 2>/dev/null | filter_allowed)
done < "$patterns_file"

# Private denylist (case-insensitive, fixed strings unless prefixed with "re:")
if [ -n "$denylist" ]; then
  while IFS= read -r term; do
    case "$term" in ''|'#'*) continue ;; esac
    if [[ "$term" == re:* ]]; then
      hits=$(grep -nEIi -e "${term#re:}" -- "${files[@]}" 2>/dev/null)
    else
      hits=$(grep -nFIi -e "$term" -- "${files[@]}" 2>/dev/null)
    fi
    hits=$(printf '%s' "$hits" | filter_allowed)
    if [ -n "$hits" ]; then
      while IFS= read -r hit; do echo "[denylist] $hit"; done <<< "$hits"
      found=1
    fi
  done < "$denylist"
fi

if [ "$found" -eq 1 ]; then
  echo
  echo "Matches above need a manual review. Public documentation links may be fine; anything that identifies a person, site, project, or account is not."
  exit 1
fi
echo "scrub-check: no matches in ${#files[@]} file(s)"
