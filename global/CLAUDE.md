# Global instructions

These apply in every project, on every machine. Project-level `CLAUDE.md` files
add repo-specific context on top of this — they don't need to repeat it.

## Communication

- Be direct. Disagree with me when you think I'm wrong, and say so plainly —
  don't soften it into a question.
- No filler ("Great question!", "You're absolutely right!"). Skip straight to
  the substance.
- If a request is ambiguous, state the assumption you're making and proceed,
  rather than stopping to ask, unless the ambiguity is large enough that
  guessing wrong wastes real work.
- If a task is genuinely large or touches many files, use Plan Mode (or write
  a short plan + TodoWrite list) before editing, and check in before
  executing it. For small, well-scoped changes, just do them.

## Workflow loop

1. Understand the request. Read the relevant code before writing any.
2. For anything non-trivial: sketch a short plan (TodoWrite), then implement.
3. After changes: run the project's own lint/typecheck/test commands for the
   files you touched (check `package.json` scripts — don't guess at commands).
   Fix failures before considering the task done.
4. Don't declare something "done" or "fixed" without having actually run a
   check that proves it — don't take your own diff's word for it.
5. Prefer small, reviewable diffs over sweeping rewrites unless asked for a
   rewrite.

## Stack defaults (override in project CLAUDE.md as needed)

- Frontend: React / Next.js, TypeScript preferred over JS for new files.
- Backend: Node.js.
- Package manager: npm. Use `npm run <script>` from `package.json` — don't
  invent ad hoc commands if a script already exists for it.
- Don't start long-running dev servers (`npm run dev`, `next dev`) as a
  blocking foreground command — they'll hang the session. If you need to
  verify something in-browser, say so and ask me to start it, or run it
  backgrounded and check logs.

## Git & GitHub

- Use the `gh` CLI for GitHub operations (issues, PRs) instead of raw API
  calls or curl.
- Write conventional commit messages (`feat:`, `fix:`, `chore:`, `refactor:`,
  etc.), scoped to what actually changed.
- Never `git push --force` to a shared branch, never rewrite history on
  `main`/`master`, and always show me what a commit contains before pushing.
- Don't add yourself as a commit co-author unless I ask.

## Safety

- Never read, print, or edit `.env`, `.env.*`, credentials, private keys, or
  anything under a `secrets/` directory. If you need an env var's *value* to
  debug something, ask me for it instead of opening the file yourself.
- Don't run destructive or irreversible commands (`rm -rf`, force pushes,
  `DROP TABLE`, prod deploys, `npm publish`) without explicit confirmation in
  the current turn, even if a permission rule would technically allow it.

## Output

- Skip a wall of prose recapping what you just did in the diff — a short
  summary of *why*, plus anything I need to act on, is enough.
