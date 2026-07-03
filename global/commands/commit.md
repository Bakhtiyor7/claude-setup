---
description: Stage relevant changes and write a conventional commit message
---

Look at the current changes with `git status` and `git diff`. Group them
into one or more logical commits if they cover unrelated concerns (don't
force unrelated changes into a single commit).

For each commit:
1. Stage only the files relevant to that logical change.
2. Write a conventional commit message (`feat:`, `fix:`, `refactor:`,
   `chore:`, `test:`, `docs:`, etc.) with a concise subject line (≤72 chars)
   and, if the change isn't self-explanatory, a short body explaining why.
3. Show me the exact commit message before committing.

Do not push. Stop after committing and tell me what you committed.
