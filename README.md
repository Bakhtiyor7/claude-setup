> **Archived (2026-10-10).** Superseded by a private, agent-neutral `agent-workflow`
> repo that installs the same rules into Claude Code, Codex, OpenCode, Gemini,
> Cursor and Grok Build. Kept read-only for reference.

# Claude Code setup — portable dotfiles

A version-controlled `~/.claude/` config you can drop on any machine
(macOS, Linux, WSL) and get the same behavior: sensible permissions,
lightweight safety hooks, three reusable subagents, a few slash commands,
and one skill — tuned for React/Next.js + Node.js work.

## Philosophy (read this before adding more stuff)

1. **CLAUDE.md carries intent, hooks carry mechanism.** Things Claude should
   *decide* (when to run tests, how to write a commit message) go in
   `CLAUDE.md` as instructions. Things that must happen *every time,
   deterministically, regardless of what Claude decides* (blocking `rm -rf`,
   formatting a file) go in a hook. Don't use a hook where an instruction
   would do — hooks that are too aggressive are exactly what makes a setup
   slow and annoying.
2. **Hooks stay fast or they get removed.** Every hook here runs in
   milliseconds and never triggers a network install (no `npx <package>`
   that isn't already installed locally). A hook that runs a full test suite
   or lint pass on *every single edit* sounds thorough but will make the
   session miserable on any real codebase — that's why formatting only runs
   if the project's local `prettier` binary already exists, and the actual
   "run tests before you call it done" instruction lives in `CLAUDE.md`,
   where Claude applies it with judgment (a one-line CSS tweak doesn't need
   the full suite; a data-layer change does).
3. **Deny rules + hooks, not just one or the other.** Permission `deny`
   rules for file reads/writes have had real enforcement bugs in some
   Claude Code releases (see `anthropics/claude-code#6631`). The
   `protect-sensitive-files.sh` hook duplicates the `.env`/secrets deny
   rules on purpose, as a backstop that doesn't depend on the permission
   layer working correctly. Test your own setup — ask Claude to read
   `.env` in a throwaway project and confirm it's actually blocked.
4. **Global config is generic, project config is specific.** `~/.claude/`
   should work identically whether you're in a Next.js app or a Node CLI
   tool. Anything project-specific (build commands, folder conventions,
   testing setup) belongs in that project's own `CLAUDE.md`, using
   `project-template/` as the starting point.

## What's in here

```
global/                  → gets symlinked to ~/.claude/
  CLAUDE.md               global instructions (workflow, git, safety, stack defaults)
  settings.json            permissions (balanced/acceptEdits) + hooks
  hooks/
    block-dangerous-bash.sh    PreToolUse(Bash) — blocks rm -rf, force-push, etc.
    protect-sensitive-files.sh PreToolUse(Read|Edit|Write) — blocks .env/secrets
    format-on-write.sh         PostToolUse(Write|Edit) — runs local prettier if present
    notify.sh                  Stop — cross-platform "Claude finished" notification
  agents/
    code-reviewer.md        read-only diff reviewer
    debugger.md              reproduces + root-causes + fixes
    test-writer.md            writes tests matching your existing conventions
  commands/
    commit.md                /commit — staged, conventional commits, no auto-push
    pr-description.md        /pr-description — PR body from the diff
    fix-issue.md              /fix-issue <issue> — investigate, plan, then fix
  skills/
    ui-verification/          verification loop for frontend changes (screenshot,
                               console check, don't just trust the diff)

project-template/        → copy into each new repo
  CLAUDE.md                fill-in-the-blanks repo context
  .claude/settings.json    thin, project-specific permission overrides

install.sh                symlinks global/ into ~/.claude (idempotent)
```

## Install

```bash
git clone <your-fork-of-this-repo> ~/dotfiles/claude-setup
cd ~/dotfiles/claude-setup
./install.sh
```

This symlinks `CLAUDE.md`, `settings.json`, `hooks/`, `agents/`, `commands/`,
and `skills/` into `~/.claude/`. It leaves `~/.claude/history.jsonl`,
`cache/`, and `projects/` (Claude Code's own runtime state) untouched, and
backs up anything that was already there.

**Any device, going forward:** push this repo to your own private (or
public — just never commit secrets into it) GitHub repo, then on a new
machine it's just `git clone` + `./install.sh`. Pull latest before starting
work if you edit it from multiple machines; there's no auto-sync here on
purpose — a config change syncing mid-session somewhere else is more
surprising than useful.

**Per-project setup:** in a new repo, `cp -r project-template/.claude
project-template/CLAUDE.md .` at the root, then fill in the placeholders.
Commit `.claude/settings.json` and `CLAUDE.md` to the repo so teammates (and
you, on another machine) get the same project context automatically.

## Why "acceptEdits" + explicit ask/deny

You asked for balanced autonomy: auto-approve safe stuff, ask for risky
stuff. `defaultMode: "acceptEdits"` auto-approves file edits/writes and
common filesystem commands, while `ask` rules force a prompt for
irreversible-ish git operations (`push`, `merge`, `reset`, `commit`) and
package operations (`install`, `publish`), and `deny` hard-blocks the
genuinely dangerous stuff (force-push, `rm -rf`, `sudo`, secrets) regardless
of mode. Evaluation order is always **deny → ask → allow**, so deny rules
can't be accidentally overridden by a broader allow rule elsewhere.

If a specific command keeps prompting you and you're confident it's safe,
add it to `allow` — don't switch the whole session to bypass/auto mode just
to silence one prompt.

## Recommended plugins (install per your judgment, not all of them)

Plugins/marketplaces change fast, so verify current names inside a session
rather than trusting any list blindly — run `/plugin marketplace list` and
`/plugin search <keyword>` to see what's actually available right now.
Worth specifically looking for, given your stack:

- **A TypeScript language-server plugin** (e.g. `typescript-lsp`) — gives
  Claude real-time type diagnostics instead of finding type errors only
  after a build. High value, low cost, for a React/Next + TS codebase.
- **An up-to-date docs/library-lookup tool** (e.g. `context7`) — fetches
  current library docs mid-task instead of relying on training data, which
  matters a lot in the fast-moving React/Next ecosystem.
- **A browser automation tool** (Playwright MCP, Chrome DevTools MCP, or
  Claude for Chrome) — pairs directly with the `ui-verification` skill
  above; without one, that skill degrades to "ask you to check."
- **A GitHub/git-workflow plugin**, if you want more than the `/commit` and
  `/pr-description` commands here.

Don't install a large plugin bundle "just in case" — each connected MCP
server's tool definitions cost context tokens even when idle, and that's
exactly the kind of thing that slows a session down without you noticing
why.

## A note on scope

This intentionally does *not* include: a persistent-memory plugin, git
worktree/parallel-session tooling, or a large multi-domain agent library
(one agent per language/framework). Those are real patterns experienced
users reach for, but they add ongoing complexity and are worth adopting
only once you've felt the specific pain they solve — bolting them on
up front is how a "universal setup" turns into 40 files you don't
remember the purpose of. Add them when you notice yourself repeating the
same manual step a third time.
