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
  (Conventional Commits, same style as `git log`). Text shown to the site's visitors: <language>.
- Commit, push and merge only as "Commits and review" describes, each after the user's OK. Never
  force-push, push to `main`, rebase, tag or rewrite history.
- Visibility: <public | private>. If public, everything committed is public: no secrets, tokens,
  personal data, internal hostnames or IPs, or personal absolute paths in code, docs or commits.
- Never invent APIs, versions or options. Check the installed version (`package.json`) and the
  docs (Angular CLI MCP, `angular-developer` skill) first.
- Browser support: this project's Baseline target is <Baseline Widely available>. Before writing
  HTML, CSS or client-side JS, look the pattern up with the `modern-web-guidance` skill and apply
  its fallbacks for anything outside the target.
- Ask before: adding or upgrading a dependency, changing CI or deployment files, deleting files
  you did not create, or touching anything outside this repository.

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

## Dependencies (supply chain)

- Ask before adding any package; prefer what Angular already provides.
- Never install a version published less than 7 days ago. Pin exact versions for new tooling.
- `.npmrc` has `strict-allow-scripts=true`. If `npm ci` or `npm install` fails with
  `ESTRICTALLOWSCRIPTS`, stop and tell the user; never approve install scripts yourself.
- Never run `npm audit fix --force`, never use `@latest` in commands or config.

## Workflow

Forge flow: anvil tracks the work, OpenSpec holds the decisions.

- **anvil** (`anvil` CLI, `anvil@anvil-hq` plugin) only tracks: priority, status, blockers and
  the journal that carries one session into the next. The session starts with its briefing.
- **OpenSpec** holds what the project decided: current requirements and business rules
  (`openspec/specs/`), why a change is made (`proposal.md`), technical decisions (`design.md`)
  and implementation tasks (`tasks.md`). A decision made in a session is written there; the
  journal only mentions it.

Every request goes through these steps:

1. **Focus.** Tie the request to an anvil item. If it is not trivial and has no item, say it is
   off-priority and offer to note it in the inbox and go back to the focus, unless the user
   decides to switch.
2. **Explore** read-only and resolve doubts before changing anything (`/opsx:explore` if needed).
3. **Classify** and say the level in one line, with the signal that decided it; the user may
   change it. Take the lowest level whose signals all hold:
   - **Trivial:** no change of behaviour (typo, copy, formatting, a dependency bump). Implement
     directly.
   - **Small:** changes behaviour, but one agent's area covers it, it touches about three files
     (specs aside) and adds no route, public API, data model, dependency or business rule. Plan
     in one paragraph, the user's OK, then that agent implements it, test first if there is
     logic. No OpenSpec change; if it outgrows these signals, stop and propose Normal.
   - **Normal:** a bounded feature. `/opsx:propose` (proposal, delta, tasks; `design.md` only for
     a technical decision) → the user reviews → `/opsx:apply` test first → `/opsx:archive`.
   - **Risky:** exposed to the Internet, authentication, personal data. Normal plus
     `/opsx:explore`, `design.md`, a full review, `/opsx:verify` and the `code-reviewer` agent.

   Trivial or Small that changes what a spec in `openspec/specs/` describes: update the spec.

4. **Track.** The item goes to doing and names the OpenSpec change, if there is one. One item
   per change: its steps are the phases only, the tasks stay in `tasks.md`.
5. **Implement** task by task, each one through the review loop in "Commits and review". Normal
   and Risky: you orchestrate, and each task goes to the agent `tasks.md` names (the rules are in
   `openspec/config.yaml`). Check each anvil step when it is completed; if something blocks, set
   the item to blocked with the reason.
6. **Close with proof:** the definition-of-done commands, the PR and the change archived, if
   any. The item goes to done only when the user confirms the merge.
7. **End of session:** the user runs `/anvil:wrap-up`, which checks the items against what was
   done and writes the journal note.

Without asking you may move an item to doing or blocked and check steps. Always ask before
creating an item, closing one (done or cancelled) or skipping a step. Change items only with the
`anvil` CLI, never by editing its files.

## Commits and review

Work on a branch, never on `main`. One logical change per commit, usually one OpenSpec task.

Review loop, for every task (or every group of OpenSpec tasks run in parallel):

1. Finish the task and run the definition of done.
2. Read your own diff for debug code, TODOs and unrelated changes, then run the `code-reviewer`
   agent and fix what it finds.
3. Stop. Summarise what changed, the real check results and what the user should look at. The
   user reviews locally (`git diff`).
4. Commit only after the user's OK. If they ask for changes, apply them and go back to step 1.

Commit message: Conventional Commits with the type's emoji in front, imperative subject under
72 characters (aim for 50) with no final period, a body that explains why when it is not obvious,
and the anvil item as a trailer:

```
✨ feat(contact): validate email after first blur

Errors shown while typing felt hostile; they now appear once the field loses focus.

Refs: <ITEM-ID>
```

| Type       | Emoji | For                                  |
| ---------- | ----- | ------------------------------------ |
| `feat`     | ✨    | New feature                          |
| `fix`      | 🐛    | Bug fix                              |
| `docs`     | 📝    | Documentation only                   |
| `style`    | 🎨    | Formatting, no logic change          |
| `refactor` | ♻️    | Restructure, same behaviour          |
| `perf`     | ⚡️    | Performance                          |
| `test`     | ✅    | Tests                                |
| `build`    | 📦️    | Build system, dependencies           |
| `ci`       | 👷    | CI                                   |
| `chore`    | 🔧    | Maintenance, configuration           |
| `revert`   | ⏪️    | Revert a commit                      |

A breaking change adds `!` after the type or scope and a `BREAKING CHANGE:` footer. Use the
Unicode emoji, never `:shortcodes:`.

Pull request and merge, once the user says the cycle is fine:

1. Check every commit subject on the branch against the format above
   (`git log main..HEAD --format=%s`) and fix any before going on.
2. `git push -u origin HEAD` (the `pre-push` hook blocks `main` and runs `npm run check`).
3. `gh pr create`: title in the commit format (it becomes the merge commit message); body with
   the anvil item, the OpenSpec change, a short summary and the definition-of-done results.
4. Ask to merge with `gh pr merge <number> --merge`. The permission prompt is the user's final
   approval; never use `--admin`, `--squash` or `--rebase`.
5. After the merge: `git switch main && git pull`, and propose closing the item with the PR as
   evidence.

## Project structure

<Short tree of `src/` and what goes where, for example:>

```
src/app/
├── <feature>/   # one folder per feature: component, template, styles, spec
├── shared/      # used by more than one feature
└── core/        # app-wide services and models
```

## Agents

OpenSpec tasks and Small changes pick their agent from this table. Add the project's own agents.
Model and effort follow the agent's purpose: analysis or finding bugs `opus`/`high`, implementing
`sonnet`/`medium`, docs `haiku`/`low`. A task may raise them (`openspec/config.yaml`).

| Agent           | Model, effort    | Use it for                                                             |
| --------------- | ---------------- | ---------------------------------------------------------------------- |
| `angular-dev`   | `sonnet`, medium | Components, templates, services, routing, signals, data files          |
| `ux-ui`         | `sonnet`, medium | Layout, SCSS, design tokens, responsive and visual checks in a browser |
| `testing`       | `sonnet`, medium | Unit tests and coverage gaps; can write the spec first                 |
| `code-reviewer` | `opus`, high     | Read-only review of the current changes before commit, push or PR      |
| `docs`          | `haiku`, low     | README, CLAUDE.md, `.claude/` files, TSDoc                             |

## Project specifics

<What Claude must know that is not obvious from the code: domain terms, where content lives,
URLs that must not change, external links, deployment constraints.>
