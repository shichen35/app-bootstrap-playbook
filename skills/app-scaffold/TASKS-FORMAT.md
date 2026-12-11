# Tasks in Jira

Tasks are Jira issues in project KAN, created in build order (Rank keeps it), one commit per issue. Search first so a rerun creates no duplicate, then for each task:

```bash
orca jira search "project = KAN AND labels = <repo>" --limit 200       # what already exists
orca jira project types --project KAN                                  # id of the Task type
orca jira create --project KAN --type <Task id> --title "<repo>: <task> (FR-…)" \
  --body "<what done means, the FRs and ADRs it cites, what it waits for>" \
  --fields-json '{"labels":["<repo>"]}'                                # milestone: add "milestone"; later work: "backlog"
```

A milestone ends with simulator screenshots, a review, and the findings in `doc/decisions.md`. The usual order:

1. docs: requirements, architecture, ADRs, decision log
2. build: project scaffold, CLAUDE.md, tools/check.sh
3. feat(core): {{parsing}} (FR-…)
4. feat(core): {{state, statistics, history}}
5. feat(core): {{engine}}
6. feat(core): {{reports, templates, rules}}
7. feat({{platform}}): {{platform implementation}}
8. feat(data): settings and storage
9. feat(app): command entry point, foreground / background
10. feat({{main}}): main screen (FR-…), milestone
11. feat(add): add and preview
12. feat({{main}}): edit, delete with undo, multi-select, actions
13. feat(detail): detail screen, milestone
14. feat(settings): settings
15. feat(reminders): reminders and notifications
16. feat(export): export, logs
17. feat(background): background work
18. feat(ui): wide screen / tablet, milestone
19. feat(widget): widgets
20. feat(store): one-time purchase, restore, limits, upgrade screen, milestone
21. feat(ads): banner and consent
22. feat(ads): rewarded trial
23. docs: README, test notes, wrap-up, milestone
