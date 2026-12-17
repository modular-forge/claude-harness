<!--
web-angular template (modular-forge/claude-harness). When applying it to a project:
- Replace everything between <angle brackets> and delete what does not apply.
- Anything that only concerns part of the code goes to .claude/rules/ (with `paths`), not here.
- Target: under 200 lines. HTML comments like this one are not sent to Claude.
-->

# <Project name>

<One or two sentences: what this project is, who it is for and where it is published.>

## Ground rules

- Talk to the user in Spanish. Everything written to the repository is in English: code,
  identifiers, comments, docs, `.claude/` files, OpenSpec proposals and specs, and commit messages
  (format in `.claude/rules/commits.md`). Text shown to the site's visitors: <language>.
- Work as `.claude/rules/workflow.md` and `.claude/rules/commits.md` describe: commit, push and
  merge each after the user's OK. Never force-push, push to `main`, rebase, tag or rewrite history.
- Visibility: <public | private>. If public, everything committed is public: no secrets, tokens,
  personal data, internal hostnames or IPs, or personal absolute paths in code, docs or commits.
- Never invent APIs, versions or options. Check the installed version (`package.json`) and the
  docs (Angular CLI MCP, `angular-developer` skill) first.
- Browser support: this project's Baseline target is <Baseline Widely available>. Before writing
  HTML, CSS or client-side JS, look the pattern up with the `modern-web-guidance` skill, retrieving
  one guide at a time, and apply its fallbacks for anything outside the target.
- Ask before: adding or upgrading a dependency, changing CI or deployment files or the builder
  options in `angular.json`, deleting files you did not create, or touching anything outside this
  repository.
- Never open `src/environments/` (settings deny it): say what to change and let the user do it.
  `src/app/app.config*.ts` may be read; editing it needs the user's OK (settings ask).
- Dependencies: never a version under 7 days old, never `@latest`; on `ESTRICTALLOWSCRIPTS`, stop
  and tell the user. The rest is in `.claude/rules/security/dependencies.md`.

## Stack

| Layer      | Technology                                               |
| ---------- | -------------------------------------------------------- |
| Framework  | Angular <version> (standalone, signals, zoneless)        |
| Rendering  | <static prerender / client-side / SSR>                   |
| Styles     | SCSS, design tokens in <`src/styles.scss`>               |
| Unit tests | Vitest through `ng test` (`@angular/build:unit-test`)    |
| Node / npm | Node from `.nvmrc`; npm pinned in `packageManager`       |
| CI/deploy  | <for example: reusable workflow, deploy on push to main> |

## Commands

```bash
npm start              # dev server, localhost only (never add --host)
npm run check          # format:check + lint + lint:styles + deps:validate + knip (pre-push hook)
npm run test:ci        # unit tests with coverage thresholds
npm run build          # production build
npm run format         # fix formatting
npx ng test --include <path/to/file.spec.ts> --watch=false   # one spec file
npx ng generate <schematic> <name>                           # components, services…
```

## Definition of done

A task is finished only when you have run these and they pass. Quote the real result in your
summary:

1. `npm run check`
2. `npm run test:ci`
3. `npm run build`

After every edit a hook formats the file with Prettier and lints it (ESLint for
`src/**/*.{ts,html}`, Stylelint for `src/**/*.scss`). Fix what it reports before moving on.
Never disable rules, add `eslint-disable` / `stylelint-disable` comments, lower coverage
thresholds or skip tests without asking.

## Project structure

What may import what: `.claude/rules/structure/app.md`. <Short tree of `src/`, for example:>

```
src/app/
├── <feature>/   # one folder per feature: component, template, styles, spec
├── shared/      # used by more than one feature
└── core/        # app-wide services and models
```

## Agents

OpenSpec tasks and Small changes pick their agent from this table. Add the project's own agents.
Model and effort follow the agent's purpose: analysis or finding bugs `opus`/`high`, implementing
`sonnet`/`medium`, docs too (they write the files that steer every agent). A task may raise them
(`openspec/config.yaml`).

| Agent           | Model, effort    | Use it for                                                             |
| --------------- | ---------------- | ---------------------------------------------------------------------- |
| `angular-dev`   | `sonnet`, medium | Components, templates, services, routing, signals, data files          |
| `ux-ui`         | `sonnet`, medium | Layout, SCSS, design tokens, responsive and visual checks in a browser |
| `testing`       | `sonnet`, medium | Unit tests and coverage gaps; can write the spec first                 |
| `code-reviewer` | `opus`, high     | Read-only review of the current changes before commit, push or PR      |
| `docs`          | `sonnet`, medium | README, CLAUDE.md, `.claude/` files, TSDoc                             |

## Project specifics

<What Claude must know that is not obvious from the code: domain terms, where content lives,
URLs that must not change, external links, deployment constraints.>
