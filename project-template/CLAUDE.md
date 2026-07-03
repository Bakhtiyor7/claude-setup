# <Project name>

Repo-specific context. Global conventions live in `~/.claude/CLAUDE.md` and
don't need to be repeated here — only put things here that are specific to
*this* repo and that Claude can't easily infer by reading the code.

## Overview

<1-3 sentences: what this app/service does, who it's for.>

## Stack

- Frontend: <e.g. Next.js 15, App Router, TypeScript, Tailwind>
- Backend: <e.g. Node.js, Express/Fastify/Next API routes, Postgres via Prisma>
- Key libraries worth knowing about: <state mgmt, data fetching, UI kit, etc.>

## Commands

| Task       | Command                |
|------------|-------------------------|
| Dev server | `npm run dev`           |
| Build      | `npm run build`         |
| Test       | `npm run test`          |
| Lint       | `npm run lint`          |
| Typecheck  | `npm run typecheck`     |
| Format     | `npm run format`        |

<Delete/add rows to match your actual package.json scripts.>

## Directory structure

<Only document the non-obvious parts — e.g. "domain logic lives in
`src/domain/`, not colocated with routes" or "shared components go in
`packages/ui/`, app-specific ones stay in `apps/web/components/`". Skip
anything a directory listing already makes obvious.>

## Conventions

- Component structure: <e.g. one component per file, colocated
  test/styles, named exports only>
- State management: <e.g. server state via React Query, local state via
  useState/useReducer, no global store unless truly cross-cutting>
- Styling: <e.g. Tailwind utility classes only, no CSS modules>
- API layer: <e.g. all backend calls go through `src/lib/api/`, don't fetch
  directly from components>
- Naming: <e.g. PascalCase components, camelCase everything else, kebab-case
  file names>

## Testing

- Framework: <e.g. Vitest + React Testing Library, Playwright for e2e>
- Where tests live: <colocated `*.test.ts(x)` / separate `__tests__/` / etc.>
- What must have tests: <e.g. all API routes, all non-trivial hooks; pure UI
  components are lower priority>

## Things to avoid

<Anything Claude has gotten wrong before, or footguns specific to this repo
— e.g. "don't use the `legacy/` folder, it's being deleted", "the staging
DB is shared, never run destructive migrations against it locally".>
