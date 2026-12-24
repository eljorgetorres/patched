#!/usr/bin/env bash
# Automated checks for scripts/scrub-check.sh and the new generic patterns.
# Fixtures are built at runtime so this file never stores token- or PII-shaped values.
set -uo pipefail

repo_root="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
cd "$repo_root" || exit 2

scrub="$repo_root/scripts/scrub-check.sh"
patterns="$repo_root/scripts/scrub-patterns.txt"
pass=0
fail=0

repeat_char() {
  local ch="$1" n="$2" out="" i
  for ((i = 0; i < n; i++)); do
    out+="$ch"
  done
  printf '%s' "$out"
}

assert_eq() {
  local name="$1" expected="$2" actual="$3"
  if [ "$expected" = "$actual" ]; then
    echo "PASS $name"
    pass=$((pass + 1))
  else
    echo "FAIL $name (expected '$expected', got '$actual')"
    fail=$((fail + 1))
  fi
}

assert_contains() {
  local name="$1" haystack="$2" needle="$3"
  if [[ "$haystack" == *"$needle"* ]]; then
    echo "PASS $name"
    pass=$((pass + 1))
  else
    echo "FAIL $name (missing '$needle')"
    echo "$haystack"
    fail=$((fail + 1))
  fi
}

assert_nonzero() {
  local name="$1" status="$2"
  if [ "$status" -ne 0 ]; then
    echo "PASS $name"
    pass=$((pass + 1))
  else
    echo "FAIL $name (expected non-zero exit, got 0)"
    fail=$((fail + 1))
  fi
}

assert_nonempty() {
  local name="$1" value="$2"
  if [ -n "$value" ]; then
    echo "PASS $name"
    pass=$((pass + 1))
  else
    echo "FAIL $name (expected non-empty text)"
    fail=$((fail + 1))
  fi
}

pattern_for() {
  local want="$1" label regex
  while IFS=$'\t' read -r label regex; do
    case "$label" in ''|'#'*) continue ;; esac
    if [ "$label" = "$want" ]; then
      printf '%s' "$regex"
      return 0
    fi
  done < "$patterns"
  return 1
}

expect_pattern_hit() {
  local label="$1" fixture_text="$2"
  local fixture out status regex grep_err
  if ! regex=$(pattern_for "$label"); then
    echo "FAIL pattern-$label (label missing from patterns file)"
    fail=$((fail + 1))
    return
  fi
  fixture=$(mktemp)
  printf '%s\n' "$fixture_text" > "$fixture"
  grep_err=$(mktemp)
  if ! grep -E -e "$regex" -- "$fixture" >/dev/null 2>"$grep_err"; then
    echo "FAIL pattern-$label (regex did not match synthetic fixture)"
    cat "$grep_err"
    fail=$((fail + 1))
    rm -f "$fixture" "$grep_err"
    return
  fi
  if [ -s "$grep_err" ]; then
    echo "FAIL pattern-$label (grep wrote to stderr)"
    cat "$grep_err"
    fail=$((fail + 1))
    rm -f "$fixture" "$grep_err"
    return
  fi
  out=$(bash "$scrub" "$fixture" 2>&1)
  status=$?
  rm -f "$fixture" "$grep_err"
  if [ "$status" -eq 1 ] && [[ "$out" == *"[$label]"* ]]; then
    echo "PASS pattern-$label"
    pass=$((pass + 1))
  else
    echo "FAIL pattern-$label (exit $status)"
    echo "$out"
    fail=$((fail + 1))
  fi
}

echo "== new pattern fixtures =="
expect_pattern_hit "re-token" "token=$(printf 're_%s' "$(repeat_char a 24)")"
expect_pattern_hit "github-pat" "token=$(printf 'github_pat_%s' "$(repeat_char A 24)")"
expect_pattern_hit "aiza-key" "token=$(printf 'AIza%s' "$(repeat_char b 35)")"
expect_pattern_hit "sbp-token" "token=$(printf 'sbp_%s' "$(repeat_char c 32)")"
expect_pattern_hit "ssn" "id=$(printf '%s-%s-%s' 123 45 6789)"
expect_pattern_hit "card" "pan=$(printf '%s%s %s%s %s%s %s%s' 12 34 56 78 90 12 34 56)"
expect_pattern_hit "routing" "routing number: $(printf '%s' 123456789)"
expect_pattern_hit "account" "account number: $(printf '%s' 123456789012)"
expect_pattern_hit "balance" "$(printf 'available %s%s: $%s' bal ance 12.34)"
expect_pattern_hit "statement" "$(printf 'account %s period' statement)"
expect_pattern_hit "local-finance-path" "$(printf '/%s/%s/.local/share/%s/export.csv' home exampleuser finance)"

echo "== clean fixture =="
clean=$(mktemp)
printf '%s\n' "no identifiers in this fixture" > "$clean"
clean_out=$(bash "$scrub" "$clean" 2>&1)
clean_status=$?
rm -f "$clean"
assert_eq "clean-fixture-exit" "0" "$clean_status"
assert_contains "clean-fixture-message" "$clean_out" "scrub-check: no matches"

echo "== invalid regex fails loudly =="
tmpdir=$(mktemp -d)
git -C "$tmpdir" init -q
mkdir -p "$tmpdir/scripts"
cp "$scrub" "$tmpdir/scripts/scrub-check.sh"
cp "$repo_root/scripts/scrub-allow.txt" "$tmpdir/scripts/scrub-allow.txt"
printf 'broken\t[unterminated\n' > "$tmpdir/scripts/scrub-patterns.txt"
printf '%s\n' "hello world" > "$tmpdir/sample.txt"
errfile=$(mktemp)
broken_out=$(cd "$tmpdir" && bash scripts/scrub-check.sh sample.txt 2>"$errfile")
broken_status=$?
broken_err=$(cat "$errfile")
assert_nonzero "invalid-regex-exit" "$broken_status"
assert_nonempty "invalid-regex-stderr" "$broken_err"
assert_contains "invalid-regex-grep-message" "$broken_err" "grep"

echo "== denylist regex error fails loudly =="
printf 'ok\thello\n' > "$tmpdir/scripts/scrub-patterns.txt"
deny=$(mktemp)
printf 're:[unterminated\n' > "$deny"
deny_err=$(mktemp)
deny_out=$(cd "$tmpdir" && bash scripts/scrub-check.sh --denylist "$deny" sample.txt 2>"$deny_err")
deny_status=$?
deny_err_text=$(cat "$deny_err")
assert_nonzero "denylist-invalid-regex-exit" "$deny_status"
assert_nonempty "denylist-invalid-regex-stderr" "$deny_err_text"
assert_contains "denylist-invalid-regex-grep-message" "$deny_err_text" "grep"

echo "== grep I/O error fails loudly =="
unreadable=$(mktemp)
printf '%s\n' "secret-shaped text" > "$unreadable"
chmod 000 "$unreadable"
io_err=$(mktemp)
io_out=$(bash "$scrub" "$unreadable" 2>"$io_err")
io_status=$?
io_err_text=$(cat "$io_err")
chmod 644 "$unreadable"
rm -f "$unreadable"
if [ "$(id -u)" -eq 0 ]; then
  echo "SKIP grep-io-error (running as root can still read mode 000 files)"
else
  assert_nonzero "grep-io-error-exit" "$io_status"
  assert_nonempty "grep-io-error-stderr" "$io_err_text"
fi

echo "== repository scan =="
repo_out=$(bash "$scrub" 2>&1)
repo_status=$?
assert_eq "repo-scan-exit" "0" "$repo_status"
assert_contains "repo-scan-message" "$repo_out" "scrub-check: no matches"

rm -rf "$tmpdir" "$errfile" "$deny" "$deny_err" "$io_err"

echo
echo "passed=$pass failed=$fail"
if [ "$fail" -ne 0 ]; then
  exit 1
fi
exit 0
