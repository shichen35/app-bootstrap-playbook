#!/bin/sh
# Fails when gitleaks finds a secret in what is about to be committed or pushed: the working tree's
# changes (staged, unstaged and untracked) and the commits that are not on origin/main yet. check.sh
# runs it as its first step. Secret values are never printed. To accept a false positive, add the
# finding's Fingerprint line to .gitleaksignore at the repo root.
set -eu
cd "$(git rev-parse --show-toplevel)"
command -v gitleaks >/dev/null || {
    echo "check-secrets: gitleaks is not installed. Run: brew install gitleaks" >&2
    exit 1
}
scan() {
    gitleaks git --redact --verbose --no-banner --log-level=warn "$@" . || {
        echo "check-secrets: gitleaks found a secret in $what. Remove it, or add its Fingerprint to .gitleaksignore if it is a false positive." >&2
        exit 1
    }
}

# Scan the real staged index first so an unstaged working-tree edit cannot mask a staged secret.
what="the staged changes"
scan --pre-commit --staged

# Every working-tree change against HEAD at once, untracked files included: stage it all in a
# scratch index, as check-stamp.sh does, so the real index is untouched.
what="the uncommitted changes"
index=$(mktemp)
trap 'rm -f "$index"' EXIT
cp "$(git rev-parse --git-dir)/index" "$index" 2>/dev/null || rm -f "$index"
GIT_INDEX_FILE=$index git add -A
(export GIT_INDEX_FILE="$index"; scan --pre-commit --staged)

if git rev-parse -q --verify HEAD >/dev/null; then
    if git rev-parse -q --verify origin/main >/dev/null; then
        what="the commits not on origin/main"
        scan --log-opts=origin/main..HEAD
    else
        what="the history"
        scan
    fi
fi
