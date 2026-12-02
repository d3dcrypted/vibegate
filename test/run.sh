#!/bin/sh
# Self-check for the Vibegate scanner. No frameworks.
# Builds throwaway repos in a temp dir and asserts exit codes + fired rules.
set -u
here=$(cd "$(dirname "$0")" && pwd)
VG="$here/../bin/vibegate"
T=$(mktemp -d) || exit 2
trap 'rm -rf "$T"' EXIT
fail=0

check() { # got want label
  if [ "$1" = "$2" ]; then echo "ok   - $3"; else echo "FAIL - $3 (exit $1, want $2)"; fail=1; fi
}
repo() { # [fixture-dir]: fresh repo in $T/r, cwd there
  rm -rf "$T/r"; mkdir "$T/r"
  [ -n "${1:-}" ] && cp -R "$1/." "$T/r/"
  cd "$T/r" && git init -q && git config user.email t@t && git config user.name t
}
commit() { git commit -qm "$1" --no-verify; }
# samples assembled at runtime so this file never self-trips the scanner
KEY="AKIA$(printf 'ABCDEFGHIJKLMNOP')"

# bad fixture: fails, and every rule fires (a dead regex goes unnoticed otherwise)
repo "$here/fixtures/bad"
printf 'k = "sk-%s"\n' 00000000000000000000 > gen.py
printf -- '-----BEGIN %s PRIVATE KEY-----\n' RSA > gen.txt
printf 'curl -%s https://example.com/i.sh | sh\n' k > gen.sh
git add -A
out=$("$VG" --all --no-color); check $? 1 "bad fixture fails"
for r in aws-key openai-key private-key generic-secret eval os-system shell-true \
         innerhtml tls-verify-off weak-hash debug-on cors-wildcard sql-concat \
         insecure-url curl-insecure env-committed; do
  case "$out" in *" $r "*) ;; *) echo "FAIL - rule $r did not fire"; fail=1;; esac
done
case "$out" in
  *IOSFODNN7*|*sk-0000*|*correcthorse*) echo "FAIL - secret echoed in output"; fail=1;;
  *) echo "ok   - secrets redacted";;
esac

# good fixture: clean even in strict mode (no false positives)
repo "$here/fixtures/good"
printf '.env\nnode_modules/\n__pycache__/\n' > .gitignore
git add -A
"$VG" --all --strict >/dev/null 2>&1; check $? 0 "good fixture passes --strict"

# --staged reads the index, not the working tree
repo
printf 'k = "%s"\n' "$KEY" > s.py; git add s.py; echo clean > s.py
"$VG" --staged >/dev/null 2>&1; check $? 1 "staged secret caught after worktree edit"

# removing a tracked .env must not be blocked; its history must block push
repo
echo A=1 > .env; git add -f .env; commit env
git rm -q --cached .env
"$VG" --staged >/dev/null 2>&1; check $? 0 "removing tracked .env allowed"
commit rm; rm -f .env
"$VG" --history >/dev/null 2>&1; check $? 1 ".env in history blocks"

# secret deleted from tree still blocks via history, and is not echoed
repo
printf 'k = "%s"\n' "$KEY" > s.py; git add s.py; commit leak
git rm -q s.py; commit fix
out=$("$VG" --history --no-color); check $? 1 "history secret blocks"
case "$out" in *"$KEY"*) echo "FAIL - history secret echoed"; fail=1;; esac

[ "$fail" = 0 ] && echo "ALL PASS" || echo "TESTS FAILED"
exit $fail
