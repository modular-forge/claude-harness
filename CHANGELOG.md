# Changelog

## web-angular 1.8.0 and node-tooling 1.3.0 (2026-12-17)

Code graph with [Graphify](https://github.com/Graphify-Labs/graphify) 0.9.129, for medium and
large projects; optional, inert until a project builds its graph.

- Base layer: `.claude/rules/code-graph.md` (loaded at launch) tells Claude to query the graph
  before searching (`def`, `callers`, `importers`, `query`, `path`, `explain`), to check
  `graphify affected` before changing a file or symbol, and to run `graphify update .` after each
  task in the main session only. `workflow.md` points to it from the Explore step.
- Base layer: `.claude/hooks/code-graph.mjs`, a SessionStart hook that runs `graphify update .`
  when `graphify-out/graph.json` exists. It reports a missing or failing `graphify` and never
  blocks.
- `settings.json` (both): the Graphify read commands and `graphify update .` are allowed,
  `graphify *install*` is denied, the hook is wired, and `GRAPHIFY_BACKEND=none` keeps files away
  from any model.
- `code-reviewer` (both): `graphify affected` on what the change touches, and a "Reach" item in
  the checklist.
- `graphify-out/` is ignored by git (node-tooling `.gitignore`, `apply-template.ps1` for every
  template): it is rebuilt locally. web-angular adds `.graphifyignore` with `src/environments/`.
- Not used: Graphify's installers (they write absolute machine paths into `CLAUDE.md`,
  `settings.json` and the committed git hooks), its git hooks (`post-commit` rewrites the graph
  after every commit), the hosted MCP server and semantic extraction.
- Projects already set up: bring the new files and the `settings.json` changes with
  `template-changes.ps1`, add `graphify-out/` to `.gitignore`, then follow the code graph step in
  the README.

## web-angular 1.7.0 and node-tooling 1.2.0 (2026-12-17)

- `docs` agent: `haiku`/`low` → `sonnet`/`medium`. It writes `CLAUDE.md` and the `.claude/`
  files that steer every other agent, so it no longer runs on the weakest model. The Agents
  table in `CLAUDE.md` and the model rule in `docs.md` and the README say so.
- `pr-review-toolkit` leaves `enabledPlugins`, the README and `apply-template.ps1`: its own
  `code-reviewer` overlapped the template's, and which one ran depended on how each description
  read. The template's `code-reviewer` (project rules, `opus`/`high`) is the reviewer. Projects
  already set up: remove the line from `.claude/settings.json` and uninstall the plugin at project
  scope.
- Leaner agents (`angular-dev`, `ux-ui`, `testing`, `docs`, `node-dev`): each file keeps its
  frontmatter, the limits of its role (only its task, never edit `tasks.md`, checks scoped to its
  own files, never commit, ask instead of deciding) and the summary it hands back. Gone: generic
  procedure current models follow on their own (read the files first, the smallest change) and
  what `CLAUDE.md`, `.claude/rules/` or `openspec/config.yaml` already say, so a rule lives in one
  place. `ux-ui` checks in the browser only the widths its change affects. `code-reviewer` keeps
  its checklist: it is project-specific.
- Two rules move out of the agents: the builder options in `angular.json` join the "Ask before"
  list in `CLAUDE.md`, and no random data without a fixed seed joins web-angular's `tests.md`.
- `rules/tests.md`: the full test run before finishing is the main session's; subagents run only
  their own files. It contradicted the agents, and rules load inside subagents too.

## web-angular 1.6.1 and node-tooling 1.1.1 (2026-12-12)

Monthly version review (newest release at least 7 days old).

- `.mcp.json`: `@playwright/mcp` 0.0.83 → 0.0.86, `chrome-devtools-mcp` 1.10.1 → 1.15.0, now
  also with `--no-performance-crux`, so performance traces no longer send page URLs to Google's
  CrUX API.
- `skills/angular-developer`: `angular/skills` commit `cc8825d` (2026-12-01): error boundaries
  (`@boundary`, Angular 22.2+), avoiding expensive work in templates, stacked `@case`, arrow
  functions in templates. Copied unchanged again: the earlier copy had its code samples
  reformatted by Prettier.
- `skills/modern-web-guidance`: 1.0.1 → 1.0.3 (`SKILL.md` and the `npx` rules in
  `settings.json`). The skill now ends with a one-line mention instead of a `### Modern Web
Guidance` section; `DISABLE_TELEMETRY=1` still turns its telemetry off.
- node-tooling CI: `actions/setup-node` v7.1.0 → v7.2.0, pinned by SHA.
- Unchanged, already the newest: `accessibility` skill, `actions/checkout` v7.0.1, gitleaks
  8.30.1, actionlint 1.7.12, `typescript` 7.0.2, `prettier` 3.10.2, `@types/node` 24.19.4
  (24.19.5 is less than 7 days old).

## web-angular 1.6.0 and node-tooling 1.1.0 (2026-12-12)

The rest of the OpenSpec flow (option A), in the base layer, so both templates get it.

- `openspec/config.yaml`:
  - `rules.proposal`: the proposal opens with the user's request word for word and adds no
    requirement or justification the user did not give (ask instead), states what is out of
    scope and justifies every new dependency.
  - `rules.specs`: observable behaviour with its error cases, one intention per change, and a
    changed requirement touches only itself, its scenarios and its task.
  - `rules.tasks`: vertical steps of about 50 lines and 3 files; one failing test per requested
    rule and none it does not need; risky tasks in a group of their own so the review goes
    deeper; a change that alters the structure updates `docs/architecture.md` in its last group.
    The rules no longer name web-angular's agent or test runner.
  - `apply`: agents do only their task, never change a test or loosen a check to pass, and stop
    on a decision the proposal and design do not make; the session stops after two failed
    attempts at a task.
- `docs/architecture.md`: new skeleton with fixed sections (overview, structure, data flow,
  external services, decisions), copied only if the project has none.
- `.claude/rules/workflow.md` points to `docs/architecture.md`.
- In a project already on the template, merge the new `rules` and `guidance` entries into its
  own `openspec/config.yaml` by hand (the apply script never overwrites it).
- The harness itself is now under the PolyForm Shield License 1.0.0.

## node-tooling 1.0.0 (2026-12-12)

First version: dependency-free Node/TypeScript tools that Node runs from their sources (type
stripping), on top of the base layer.

- `CLAUDE.md` skeleton (95 lines): no runtime dependencies, exactly three pinned dev
  dependencies (`typescript`, `@types/node`, `prettier`), never bypass the git hooks, stack,
  commands, definition of done (`npm run check`), structure and agents.
- Rules: `typescript.md` (erasable syntax only, `.ts` imports, ES modules, `unknown` and
  validators, errors and exit codes), `tests.md` (`node:test`, the CLI as a child process,
  temporary folders, no network or real home folder), `security/processes-and-files.md` (no
  shell, paths kept inside the working folder, atomic writes, no secrets in output, local servers
  on `127.0.0.1`) and `structure/app.md`.
- Agents with model and effort by purpose: `node-dev` and `testing` (`sonnet`, `medium`),
  `code-reviewer` (`opus`, `high`), `docs` (`haiku`, `low`).
- `.claude/settings.json`: the common permissions of `web-angular`, the tool's commands allowed,
  `--no-verify` denied; `.claude/hooks/format.ts` runs Prettier on every edited file.
- Project base: `package.json`, strict `tsconfig.json`, `.npmrc` (`ignore-scripts`,
  `save-exact`, `engine-strict`), Prettier, `.githooks/` (gitleaks before a commit; `main`
  refused and `npm run check` before a push), CI on Linux and Windows with gitleaks and
  actionlint, Dependabot, and a minimal CLI with three tests.
- Tried on a new project: `apply-template.ps1`, `npm install`, `npm run check` (format, `tsc`,
  tests), the format hook and both git hooks.

## web-angular 1.5.0 (2026-12-12)

Shared base layer, so every template keeps the same flow.

- `templates/base/` holds what every template shares: `.claude/rules/workflow.md` and
  `.claude/rules/commits.md` (the Workflow and "Commits and review" sections of `CLAUDE.md`, now
  rules without `paths`, loaded at launch), `.claude/rules/security/dependencies.md` and `ci.md`,
  and `openspec/config.yaml`, generalised so they name no template's agents or tools.
- `CLAUDE.md` drops those two sections (199 to 98 lines) and points to the rules. In a project
  already on the template, remove the two sections from `CLAUDE.md` when the new rules arrive.
- `apply-template.ps1` copies the template, then the base files the template does not have; what
  differs per template (ignore lines, tools of the edit hook, manual steps) lives in one table.
  `template-changes.ps1` diffs the template and the base layer together.

## web-angular 1.4.1 (2026-12-12)

- `.claude/settings.json`: Claude may read `src/app/app.config*.ts` again, so it can see the
  app's providers; editing it asks the user first (it was denied in 1.4.0). `src/environments/`
  stays denied for reading and editing.

## web-angular 1.4.0 (2026-12-12)

Agents per task, a small level, model and effort by purpose, and rules per folder.

- `CLAUDE.md`: a fourth level, **Small**, between Trivial and Normal, decided with objective
  signals (one agent's area, about three files, no new route, public API, data model, dependency
  or business rule). Small work skips OpenSpec: a one-paragraph plan, the user's OK and one agent.
  Claude states the level and the signal that decided it.
- `openspec/config.yaml` (new; `openspec init` keeps it): every task ends with its agent
  (`→ angular-dev`), taken from the Agents table so a project's own agents count, names its files
  and may raise model or effort (`(effort: high)`). Each `## N.` group is a batch of tasks that
  share no files. During `/opsx:apply` the main session orchestrates: it launches the agents of a
  group at once in the same working tree (worktrees start from `main`, so they are not used), runs
  the definition of done and the review once per group, and commits each task on its own.
- Agents: `model` and `effort` by purpose. `code-reviewer` moves to `opus` at `high`;
  implementers stay on `sonnet` at `medium`; `docs` on `haiku` at `low`. Agents a project adds
  follow the same rule (`docs` applies it). Implementers run only checks scoped to their files;
  the main session runs `check`, `test:ci` and `build`.
- `.claude/rules/security/` (dependencies, public assets, server code, CI) and
  `.claude/rules/structure/app.md` (folder boundaries of `src/app/`, adapted per project). The
  supply chain section of `CLAUDE.md` moves to `security/dependencies.md`, leaving its essentials
  in the ground rules.
- `.claude/settings.json`: Claude may not read or edit `src/environments/` or
  `src/app/app.config*.ts`; it tells the user what to change there.
- Adjustments from the first project on 1.3.0:
  - Deny rules: pushes with `+`, `:main` or `refs/heads/main`, and `gh pr merge` with
    `--admin`, `--squash`, `--rebase`, `-s` or `-r` anywhere in the command.
  - `CLAUDE.md`: the ground rule on commit messages points to "Commits and review" (it
    contradicted the emoji format); `/opsx:archive` runs on the branch before the PR, so specs
    change in the same PR; Modern Web Guidance guides are retrieved one at a time; tasks Vitest
    cannot exercise are verified in a browser and recorded in the PR.
  - `apply-template.ps1` ignores `.playwright-mcp/` and `.impeccable/` in `.gitignore` and
    `.prettierignore`; `template-changes.ps1` explains `git apply -p` and `--include`.
  - README: `/opsx:verify` needs a profile other than `core`.

## web-angular 1.3.0 (2026-11-24)

Commits, local review and merge.

- `CLAUDE.md`: new "Commits and review" section. Review loop per task: definition of done, own
  diff, `code-reviewer` agent, then stop; the user reviews locally and Claude commits only after
  their OK. Commit messages are Conventional Commits with the type's emoji in front (one fixed
  emoji per type) and a `Refs: <item>` trailer. When the user says the cycle is fine, Claude
  checks the commit subjects, pushes the branch, opens the PR and asks to merge it with a merge
  commit; that prompt is the user's final approval.
- `.claude/settings.json`: `git push -u origin HEAD`, `gh pr create` and `gh pr view` allowed;
  any other push and `gh pr merge` ask; force pushes, pushes to `main` and `--admin`, `--squash`
  or `--rebase` merges denied. Push and merge were denied before.
- `.husky/pre-push`: refuses pushes to `main`, then runs `npm run check` (`CLAUDE.md` already said
  the check ran there, but the hook was not in the template).
- README: the repository settings for merge commits only, with the PR title and description as
  the merge message and branches deleted after the merge.

## web-angular 1.2.0 (2026-11-24)

Modern Web Guidance: agents look up modern HTML/CSS/JS patterns instead of writing outdated ones.

- `.claude/skills/modern-web-guidance/`: Chrome's skill, vendored from the npm package 1.0.1, with
  `@latest` replaced by `@1.0.1` so the CLI it runs through `npx` (and the guides inside it) stays
  pinned.
- `.claude/settings.json`: `DISABLE_TELEMETRY=1` (the CLI otherwise sends every search query to
  Google), and `npx -y modern-web-guidance@1.0.1 search|retrieve` allowed without asking, for Bash
  and PowerShell. `legacy-scan` still asks.
- `CLAUDE.md`: a ground rule declares the project's Baseline target (default: Baseline Widely
  available) and asks to consult the skill before writing HTML, CSS or client-side JS.

## web-angular 1.1.0 (2026-11-14)

Forge flow: anvil tracks the work, OpenSpec holds the decisions.

- `CLAUDE.md`: the Workflow section describes the lifecycle of a request (focus, explore,
  classify, track, implement, close with proof, end of session) and replaces "small fixes can
  skip OpenSpec" with three levels (trivial, normal, risky) decided with the resumption test:
  could the work be picked up again with only the request and the `git diff`?
- `.claude/settings.json`: the `anvil@anvil-hq` plugin is enabled and its marketplace declared.
  Allowed without asking: the read-only anvil commands, moving an item to doing or blocked and
  checking steps. Creating or closing items, skipping steps and journal notes still ask.
- Removed the `session-context-log` skill: the anvil journal, written by `/anvil:wrap-up`, carries
  the continuity between sessions, and decisions go to OpenSpec. In a project that already has
  the skill, delete `.claude/skills/session-context-log/`; existing logs in `docs/context/` stay.
- `docs` agent: no longer writes session logs.
- `apply-template.ps1`: the manual steps include installing the anvil plugin and running
  `anvil project link`.

## web-angular 1.0.1 (2026-10-23)

- `.claude/settings.json`: `"disableClaudeAiConnectors": true`. The project opts out of the
  claude.ai connectors (mail, calendar, notes…): they are not needed to code, their server
  instructions take context on every turn, and they widen what a prompt injection from a browsed
  page could reach.

## web-angular 1.0.0 (2026-10-22)

First version, built from the harness and decisions of earlier projects.

- Starter `CLAUDE.md` (under 200 lines, with placeholders to fill in). Everything written to the
  repository is in English; Claude talks to the user in Spanish.
- Path-scoped rules: `angular.md`, `styles.md`, `tests.md`.
- Subagents: `angular-dev`, `ux-ui`, `testing`, `code-reviewer` (read-only), `docs`. Models by
  alias (`sonnet`, `haiku`), no pinned model IDs.
- `PostToolUse` hook (`.claude/hooks/lint.mjs`): Prettier plus ESLint or Stylelint on the edited
  file.
- Permissions: an earlier project's deny list, extended and repeated for PowerShell; reading `.env` files and
  the user's credentials is denied.
- Pinned MCP servers: `ng mcp`, `@playwright/mcp@0.0.83`, `chrome-devtools-mcp@1.10.1`.
- Skills: `angular-developer` (angular/skills `d34ef97`), `accessibility`
  (addyosmani/web-quality-skills `afa8da9`), `session-context-log`.
- `.husky/pre-commit` running gitleaks.
- Scripts `apply-template.ps1` and `template-changes.ps1`.
