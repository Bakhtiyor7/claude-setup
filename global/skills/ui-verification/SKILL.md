---
name: ui-verification
description: Use this after making any visible change to a React/Next.js UI (new component, layout change, styling change, interaction change) to actually verify it renders and behaves correctly, instead of assuming the diff is correct. Trigger on requests like "build a component", "fix this UI bug", "change the layout/styling", or before saying a frontend change is done.
---

# UI verification loop

Don't declare a frontend change finished just because the code compiles.
Verify it did what was intended.

## Steps

1. **Confirm a dev server is available.** Don't start one yourself in the
   foreground (it blocks the session). If none is running, ask the user to
   start it, or start one backgrounded (`npm run dev > /tmp/dev.log 2>&1 &`)
   and check `/tmp/dev.log` for compile errors before proceeding.

2. **Check for compile/type errors first** — `npm run typecheck` / `npm run
   build` if there's any doubt, since a runtime check on broken output is
   wasted effort.

3. **Visually verify, if a browser tool is available** (Playwright MCP,
   Chrome DevTools MCP, `claude in chrome`, or similar — check what's
   connected before assuming none is). Navigate to the affected route and:
   - Take a screenshot and actually look at it against what was asked for.
   - Check the browser console for errors/warnings introduced by the change.
   - If the change is interactive, actually exercise the interaction
     (click, type, submit) rather than just eyeballing the static render.
   - If layout/responsiveness was part of the ask, check at least one
     narrow (mobile) and one wide viewport.

4. **If no browser tool is available**, say so explicitly and fall back to:
   run the relevant component/integration tests, and ask the user to
   glance at it before you call it done — don't silently skip verification
   and claim it works.

5. **Report what you actually checked**, not just what you changed. "Verified
   in-browser, no console errors, matches the mock" is a claim you should
   only make if you did it.

## Anti-patterns to avoid

- Don't run a full E2E suite for a one-line CSS tweak — match verification
  effort to the size of the change.
- Don't screenshot and then not actually look at whether it matches the
  ask.
- Don't claim "should work now" as a substitute for having checked.
