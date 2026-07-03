---
description: Investigate and fix a described bug/issue, plan-first
argument-hint: "[issue number, URL, or description]"
---

Issue: $ARGUMENTS

1. If this is an issue number/URL and `gh` is available, fetch the issue
   details first (`gh issue view`). Otherwise treat the argument as the
   description directly.
2. Find the relevant code and reproduce the problem if it's reproducible
   (failing test, script, or clear repro steps).
3. Before changing anything, give me a short plan: what you think is wrong,
   where, and how you intend to fix it.
4. Once I confirm (or if the fix is small and obviously correct), implement
   it, then run the relevant tests/lint/typecheck for the affected area.
5. Summarize what was wrong and what changed.
