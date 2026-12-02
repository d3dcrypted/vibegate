#!/bin/sh
# Self-check for the Vibegate scanner. No frameworks.
# Runs vibegate against fixtures and asserts the exit code.
set -u
here=$(cd "$(dirname "$0")" && pwd)
VG="$here/../bin/vibegate"
fail=0

run() { # dir mode expected_code label
  ( cd "$1" && git init -q . 2>/dev/null; git add -A 2>/dev/null; "$VG" "$2" >/dev/null 2>&1 ); code=$?
  rm -rf "$1/.git"
  if [ "$code" = "$3" ]; then echo "ok   - $4 (exit $code)"; else echo "FAIL - $4 (exit $code, want $3)"; fail=1; fi
}

run "$here/fixtures/bad"  --all     1 "bad fixture must fail"
run "$here/fixtures/good" --all     0 "good fixture must pass"

# unit-style: a fake AWS key is caught
grep -rl 'AKIA' "$here/fixtures/bad" >/dev/null 2>&1 || { echo "FAIL - bad fixture missing trigger sample"; fail=1; }

[ "$fail" = 0 ] && echo "ALL PASS" || echo "TESTS FAILED"
exit $fail
