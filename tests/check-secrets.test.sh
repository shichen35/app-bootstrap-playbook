#!/bin/sh
# Runs check-secrets.sh against a throwaway git repo. Needs gitleaks.
# Usage: tests/check-secrets.test.sh
set -u
script="$(cd "$(dirname "$0")/.." && pwd)/skills/app-scaffold/scripts/common/check-secrets.sh"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
failures=0
cd "$work"
git init -q
commit() { git add -A && git -c user.name=t -c user.email=t@t commit -q -m "$1"; }

expect() {
    out=$(sh "$script" 2>&1)
    code=$?
    if [ "$code" != "$2" ]; then
        echo "FAIL $1: expected $2, got $code"
        failures=$((failures + 1))
    elif echo "$out" | grep -q "$token"; then
        echo "FAIL $1: the secret was printed"
        failures=$((failures + 1))
    else
        echo "ok   $1"
    fi
}

# Put together at run time so this file holds no token-shaped string.
token="ghp_$(echo aB3dE5fG7hJ9kL1mN2pQ4rS6tU8vW0xYz12a)"
expect "empty repo passes" 0
echo hi >a.txt
commit init
expect "clean repo passes" 0
echo "token = \"$token\"" >new.txt
expect "untracked secret fails" 1
git add new.txt
expect "staged secret fails" 1
echo "clean" >new.txt
expect "staged secret edited away in working tree still fails" 1
git reset -q
rm new.txt
echo "token = \"$token\"" >>a.txt
expect "unstaged secret fails" 1
echo "a.txt:github-pat:2" >.gitleaksignore
expect ".gitleaksignore accepts an uncommitted finding" 0
rm .gitleaksignore
commit leak
expect "secret in history fails without origin/main" 1
git update-ref refs/remotes/origin/main HEAD~1
expect "secret in a commit not on origin/main fails" 1
echo "$(git rev-parse HEAD):a.txt:github-pat:2" >.gitleaksignore
commit ignore
expect ".gitleaksignore accepts the finding" 0
git update-ref refs/remotes/origin/main HEAD
expect "pushed history passes" 0
out=$(PATH=/usr/bin:/bin sh "$script" 2>&1)
case "$?$out" in
1*"brew install gitleaks"*) echo "ok   missing gitleaks fails with the install hint" ;;
*) echo "FAIL missing gitleaks: $out"; failures=$((failures + 1)) ;;
esac

[ "$failures" -eq 0 ] && echo "all passed" || { echo "$failures failed"; exit 1; }
