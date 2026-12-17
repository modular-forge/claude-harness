<!--
node-tooling template (modular-forge/claude-harness). When applying it to a project:
- Replace everything between <angle brackets> and delete what does not apply.
- Anything that only concerns part of the code goes to .claude/rules/ (with `paths`), not here.
- The flow and the commit rules come from the base layer: .claude/rules/workflow.md and
  .claude/rules/commits.md.
- Target: under 200 lines. HTML comments like this one are not sent to Claude.
-->

# <Project name>

<One or two sentences: what the tool does, who uses it and how it is distributed (npm package,
git clone, internal use).>

## Ground rules

- Talk to the user in Spanish. Everything written to the repository is in English: code,
  identifiers, comments, docs, `.claude/` files, OpenSpec proposals and specs, and commit messages
  (format in `.claude/rules/commits.md`).
- Work as `.claude/rules/workflow.md` and `.claude/rules/commits.md` describe: commit, push and
  merge each after the user's OK. Never force-push, push to `main`, rebase, tag or rewrite history.
- Visibility: <public | private>. If public, everything committed is public: no secrets, tokens,
  personal data, internal hostnames or IPs, or personal absolute paths in code, docs, tests or
  commits.
- Never invent APIs, versions or options. Check the Node version in `engines` (`package.json`)
  and the Node documentation for that version before using an API.
- No runtime dependencies: only `node:` built-in modules. Exactly three dev dependencies,
  pinned: `typescript`, `@types/node` and `prettier`. Any other needs the user's OK and a reason
  Node cannot cover it.
- Dependencies: never a version under 7 days old, never `@latest`. `.npmrc` sets
  `ignore-scripts=true`: if a tool needs an install script, stop and tell the user. The rest is
  in `.claude/rules/security/dependencies.md`.
- Ask before: changing CI, deleting files you did not create, or touching anything outside this
  repository.
- Never bypass the git hooks (`--no-verify`). If the pre-commit hook rejects a file, the file does
  not belong in the repository.

## Stack

| Layer    | Technology                                                                                                                                    |
| -------- | --------------------------------------------------------------------------------------------------------------------------------------------- |
| Runtime  | Node.js <24> or later (`engines` in `package.json`), ES modules                                                                               |
| Language | TypeScript run directly by Node (type stripping): no build step, no output files                                                              |
| Deps     | None at runtime. Dev only: `typescript`, `@types/node`, `prettier` (pinned)                                                                   |
| Tests    | `node:test` and `node:assert/strict`                                                                                                          |
| CI       | GitHub Actions: `npm run check` on Linux and Windows, gitleaks, actionlint                                                                    |
| Install  | From the repository (`git clone`, `npm link`): Node does not strip types inside `node_modules`, so publishing to npm needs a build step first |

## Commands

```bash
npm run check                    # format:check + typecheck + tests (also the pre-push hook)
npm test                         # all tests
node --test test/<file>.test.ts  # one test file
npm run typecheck                # tsc, strict, no output
npm run format                   # fix formatting
npm run hooks                    # activate the git hooks in this clone (once)
node bin/<tool>.ts <args>        # run the tool from the sources
```

## Definition of done

A task is finished only when `npm run check` passes. Quote the real result in your summary.

After every edit a hook formats the file with Prettier. Never skip, delete or weaken a test,
loosen `tsconfig.json`, or add `@ts-ignore` / `@ts-expect-error` to go green without asking.

## Project structure

What may import what: `.claude/rules/structure/app.md`. <Short tree, for example:>

```
bin/<tool>.ts   # entry point: hands process.argv to src/cli.ts and sets the exit code
src/            # the code, one module per concern; pure logic apart from I/O
test/           # node:test files (<module>.test.ts), made-up data only
scripts/        # maintenance scripts run with node, never imported by src/
.githooks/      # pre-commit (gitleaks), pre-push (refuses main, runs npm run check)
```

## Agents

OpenSpec tasks and Small changes pick their agent from this table. Add the project's own agents.
Model and effort follow the agent's purpose: analysis or finding bugs `opus`/`high`, implementing
`sonnet`/`medium`, docs too (they write the files that steer every agent). A task may raise them
(`openspec/config.yaml`).

| Agent           | Model, effort    | Use it for                                                          |
| --------------- | ---------------- | ------------------------------------------------------------------- |
| `node-dev`      | `sonnet`, medium | Modules in `src/`, the entry point, scripts, error handling, CLI UX |
| `testing`       | `sonnet`, medium | `node:test` specs and coverage gaps; can write the test first       |
| `code-reviewer` | `opus`, high     | Read-only review of the current changes before commit, push or PR   |
| `docs`          | `sonnet`, medium | README, CLAUDE.md, `.claude/` files, JSDoc on the public API        |

## Project specifics

<What Claude must know that is not obvious from the code: domain terms, data formats that are a
public contract, commands or flags that must not change, platforms to support.>
