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

# grep exit codes: 0 = matches, 1 = no matches, >1 = error.
# Errors must fail the scan; discarding stderr would hide a broken regex.
run_grep() {
  local output status
  output=$(grep "$@")
  status=$?
  if [ "$status" -gt 1 ]; then
    echo "scrub-check: grep exited ${status}" >&2
    return 2
  fi
  printf '%s' "$output"
  return 0
}

# Drop hits that match an allowlist regex (reviewed, public, non-identifying).
filter_allowed() {
  local input allow_patterns allow_status filtered grep_status
  input=$(cat)
  if [ ! -f "$allow_file" ]; then
    printf '%s' "$input"
    return 0
  fi
  allow_patterns=$(grep -vE '^[[:space:]]*(#|$)' "$allow_file")
  allow_status=$?
  if [ "$allow_status" -gt 1 ]; then
    echo "scrub-check: failed to parse allowlist" >&2
    return 2
  fi
  if [ -z "$allow_patterns" ]; then
    printf '%s' "$input"
    return 0
  fi
  filtered=$(printf '%s\n' "$input" | grep -vEif <(printf '%s\n' "$allow_patterns"))
  grep_status=$?
  # grep -v returns 1 when every line is filtered out.
  if [ "$grep_status" -gt 1 ]; then
    echo "scrub-check: allowlist grep exited ${grep_status}" >&2
    return 2
  fi
  printf '%s' "$filtered"
  return 0
}

emit_hits() {
  local label="$1"
  local hits="$2"
  local hit
  [ -n "$hits" ] || return 0
  while IFS= read -r hit; do
    [ -n "$hit" ] || continue
    echo "[$label] $hit"
    found=1
  done <<< "$hits"
}

# Generic patterns
while IFS=$'\t' read -r label regex; do
  case "$label" in ''|'#'*) continue ;; esac
  [ -n "$regex" ] || continue
  hits=$(run_grep -nEIo -e "$regex" -- "${files[@]}") || exit 2
  hits=$(printf '%s' "$hits" | filter_allowed) || exit 2
  emit_hits "$label" "$hits"
done < "$patterns_file"

# Private denylist (case-insensitive, fixed strings unless prefixed with "re:")
if [ -n "$denylist" ]; then
  while IFS= read -r term; do
    case "$term" in ''|'#'*) continue ;; esac
    if [[ "$term" == re:* ]]; then
      hits=$(run_grep -nEIi -e "${term#re:}" -- "${files[@]}") || exit 2
    else
      hits=$(run_grep -nFIi -e "$term" -- "${files[@]}") || exit 2
    fi
    hits=$(printf '%s' "$hits" | filter_allowed) || exit 2
    emit_hits "denylist" "$hits"
  done < "$denylist"
fi

if [ "$found" -eq 1 ]; then
  echo
  echo "Matches above need a manual review. Public documentation links may be fine; anything that identifies a person, site, project, or account is not."
  exit 1
fi
echo "scrub-check: no matches in ${#files[@]} file(s)"
