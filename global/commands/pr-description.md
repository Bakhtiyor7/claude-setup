---
description: Generate a PR description from the diff against the base branch
argument-hint: "[base-branch, defaults to main]"
---

Diff the current branch against `${ARGUMENTS:-main}`. Write a PR description
with:

- **Summary**: 2-4 sentences on what changed and why (the why matters more
  than the what — infer intent from commit messages/code if not obvious).
- **Changes**: bullet list of the notable changes, grouped logically.
- **Testing**: how this was verified (tests run, manual checks) — check what
  actually exists/was run, don't invent testing steps.
- **Risk/rollout notes**: anything a reviewer should pay extra attention to
  (migrations, breaking changes, feature flags), only if applicable.

Keep it tight — a reviewer should be able to read it in under a minute.
Don't create the PR yourself; just give me the description to review.
