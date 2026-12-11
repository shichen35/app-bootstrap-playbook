#!/bin/sh
# SessionStart: in a playbook project (one with tools/check.sh), tells the agent where the task list is,
# so a resumed, cleared or compacted session picks up at the first open issue.
# shortcut: prints the query instead of running it (no network at session start); query Jira here if agents skip it.
input=$(cat)
cwd=$(printf '%s' "$input" | jq -r '.cwd // empty' 2>/dev/null)
[ -n "$cwd" ] && { cd "$cwd" 2>/dev/null || exit 0; }
root=$(git rev-parse --show-toplevel 2>/dev/null) || root=$PWD
[ -x "$root/tools/check.sh" ] || exit 0
# The label is the repo's name, also inside a linked worktree.
common=$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null) && root=$(dirname "$common")

echo "Tasks are in Jira: orca jira search \"project = KAN AND labels = $(basename "$root") AND statusCategory != Done ORDER BY Rank\""
echo "Before starting one, check git status for uncommitted work from an earlier session (app-task-loop)."
