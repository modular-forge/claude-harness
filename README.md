# claude-harness

Claude Code harness templates for the `modular-forge` projects: instructions (`CLAUDE.md`),
path-scoped rules, subagents, skills, a lint hook, permissions, MCP servers and a gitleaks hook.
Each project **copies** a template when it starts and adapts it in its own repository; this
repository only keeps the generic base.

One branch (`main`). Each template is a folder under `templates/`; `templates/base/` holds what
every template shares.

Everything in this repository and in the projects is written in English. Claude talks to the user
in Spanish.

> **Personal harness, provided as is.** It is shared as a reference, not maintained as a product:
> it follows one person's preferences (Windows, Spanish conversation, the `anvil` tracker) and
> changes when they do. There is no support, and issues or pull requests may go unanswered. To use
> it, copy a template and adapt it in your own repository (see [Licence](#licence)).

## Templates

| Template       | For                                                                 | Version |
| -------------- | ------------------------------------------------------------------- | ------- |
| `web-angular`  | Angular websites (standalone, Vitest, prerender)                    | 1.8.0   |
| `node-tooling` | Dependency-free Node/TypeScript tools (type stripping, `node:test`) | 1.3.0   |

## Base layer (`templates/base/`)

What every template shares. `apply-template.ps1` copies the chosen template, then each base file
the template does not have itself: a template overrides a base file by shipping the same path.

| Path                           | What it is                                                                                                                                                                                                                                                                                                           |
| ------------------------------ | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `.claude/rules/workflow.md`    | The forge flow: focus, explore, classify (trivial, small, normal, risky), track, implement, close. No `paths`: loaded at launch                                                                                                                                                                                      |
| `.claude/rules/commits.md`     | Review loop, commit format, pull request and merge. No `paths`: loaded at launch                                                                                                                                                                                                                                     |
| `.claude/rules/security/`      | `dependencies.md` (supply chain) and `ci.md` (GitHub workflows), loaded when Claude touches matching files                                                                                                                                                                                                           |
| `.claude/rules/code-graph.md`  | How Claude reads the Graphify code graph (`graphify-out/`): before searching, `affected` before changing or reviewing, `graphify update .` after each task in the main session only, never semantic extraction, installers or the hosted MCP. No `paths`: loaded at launch, inert until the project builds its graph |
| `.claude/hooks/code-graph.mjs` | SessionStart hook: `graphify update .` (incremental, AST only) when the project has a graph; says so if `graphify` is missing or fails, never blocks                                                                                                                                                                 |
| `openspec/config.yaml`         | OpenSpec config: proposals open with the user's literal request and add nothing the user did not give; one intention per change; small vertical tasks, test first, each naming its agent; `/opsx:apply` delegates tasks to their agents and stops after two failed attempts (`openspec init` keeps it)               |
| `docs/architecture.md`         | Skeleton of the current structure (overview, structure, data flow, external services, decisions), updated by the last group of a change that alters it                                                                                                                                                               |

`settings.json` is not shared: Claude Code reads a single project settings file, so each template
keeps its own copy of the common permissions, including the Graphify read commands, the
SessionStart hook and `GRAPHIFY_BACKEND=none`.

**Code graph.** [Graphify](https://github.com/Graphify-Labs/graphify) turns the source files into
a graph (imports, calls, decorators, tests) that Claude queries before it greps: worth it in
medium and large projects, optional in small ones (without `graphify-out/graph.json` the rule and
the hook do nothing). It parses `.ts`, `.js`, `.json`, `.yaml`, `.ps1` and `.sh` locally with
tree-sitter; HTML templates, styles and Markdown stay out, because Graphify only reads them
through a model. The graph is not committed: Graphify's `post-commit` hook would rewrite it after
every commit, so the SessionStart hook and the main session after each task keep it current
instead. Graphify's own installers (`graphify install`, `graphify claude install`,
`graphify hook install`) are denied: they write absolute paths of the machine into `CLAUDE.md`,
`.claude/settings.json` and the committed git hooks.

## What `web-angular` contains

On top of the base layer:

| Path                                  | What it is                                                                                                                                                                                                         |
| ------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `CLAUDE.md`                           | Project instructions skeleton. Everything between `<angle brackets>` is filled in per project                                                                                                                      |
| `.claude/settings.json`               | Permissions (denies destructive git, deletions, `npm audit fix`, approving install scripts, reading `.env` and credentials, opening `src/environments/`; editing `app.config*.ts` asks), hook and official plugins |
| `.claude/hooks/lint.mjs`              | After every edit: Prettier on the file, then ESLint (`src/**/*.{ts,html}`) or Stylelint (`src/**/*.scss`). Failures are shown to Claude                                                                            |
| `.claude/rules/`                      | Rules loaded only when Claude touches matching files: `angular.md`, `styles.md`, `tests.md`; `security/public-assets.md` and `security/server.md` and `structure/app.md` (folder boundaries, adapted per project)  |
| `.claude/agents/`                     | `angular-dev`, `ux-ui`, `testing`, `code-reviewer` (read-only) and `docs`                                                                                                                                          |
| `.claude/skills/angular-developer/`   | Official Angular skill (vendored; see "Provenance")                                                                                                                                                                |
| `.claude/skills/accessibility/`       | WCAG 2.2 accessibility skill (vendored; see "Provenance")                                                                                                                                                          |
| `.claude/skills/modern-web-guidance/` | Chrome's Modern Web Guidance skill: modern HTML/CSS/JS patterns checked against the Baseline target (vendored, CLI pinned; see "Provenance")                                                                       |
| `.graphifyignore`                     | Leaves `src/environments/` out of the code graph, as settings deny reading it                                                                                                                                      |
| `.mcp.json`                           | MCP servers with pinned versions: Angular CLI (`ng mcp`), Playwright and Chrome DevTools                                                                                                                           |
| `.husky/pre-commit`                   | gitleaks on what is about to be committed; cancels the commit if it finds a secret                                                                                                                                 |
| `.husky/pre-push`                     | Refuses pushes to `main`, then `npm run check`; cancels the push if either fails                                                                                                                                   |

Every template works with the **forge flow**, described in `.claude/rules/workflow.md`:
[anvil](https://github.com/modular-forge/anvil-hq) tracks the work (priority, status, blockers and
the journal between sessions) and OpenSpec holds the decisions (requirements, proposals, designs
and tasks). Work is classified as trivial, small, normal or risky with objective signals (one
agent's area, about three files, no new route, API, data model, dependency or business rule for
small); trivial and small work skip OpenSpec.
`settings.json` enables the `anvil@anvil-hq` plugin, whose session hook prints the project's
briefing, and allows the anvil commands Claude may run without asking: reading, moving an item to
doing or blocked and checking steps. Creating or closing items and skipping steps still ask.

The subagents are generic and short: they read the project specifics from `CLAUDE.md` and
`.claude/rules/`, which subagents load too, and their own file holds only their tools, model and
effort, the limits of their role and the summary they hand back. Adapting the template to a
project is mostly a matter of filling in `CLAUDE.md`. In normal and risky work every OpenSpec task
ends with the agent that carries it out (`→ angular-dev`), chosen from the Agents table in
`CLAUDE.md`, so agents a project adds count too; during `/opsx:apply` the main session hands each
task to its agent and reviews the result. Each
`## N.` group in `tasks.md` is a batch of tasks that share no files: their agents run in parallel
in the same working tree (worktrees start from `main`, so they are not used), run only checks
scoped to their files, and the main session runs the definition of done and the review once per
group. Each agent sets `model` and `effort` by purpose (analysis or finding bugs on `opus` at
`high`, implementers and docs on `sonnet` at `medium`), and a task can raise them
with `(model: …)` or `(effort: …)` after its agent; the main session's model and effort are left
to the user (`/model`, `/effort`).

`Bash(...)` permission rules are repeated as `PowerShell(...)`: on Windows Claude Code may use
either tool, and the rules of one do not cover the other. **Deny rules are not a security
boundary** (the Claude Code docs say so: `git -C . push` does not match `Bash(git push*)`); what
really protects the repository are the Husky hooks and the PR review.

Commits and review (`.claude/rules/commits.md`): Claude finishes a task, runs the
definition of done and the `code-reviewer` agent, and stops; the user reviews the diff locally and
Claude commits only after their OK. Messages are Conventional Commits with the type's emoji in
front (`✨ feat(scope): …`) and a `Refs: <item>` trailer that links the commit to its anvil item.
When the user says the cycle is fine, Claude checks the commit subjects, pushes the branch
(`git push -u origin HEAD`, allowed), opens the PR (allowed) and asks to merge it with
`gh pr merge <n> --merge`: that permission prompt is the user's final approval. Merges are merge
commits, so the task commits stay in `main` and `git log --first-parent main` shows one line per
change. Any other push and every merge ask; force pushes, pushes to `main` and `--admin`,
`--squash` or `--rebase` merges are denied, and the `pre-push` hook refuses pushes to `main` even
when they come from the user's own terminal (private repositories on GitHub Free have no branch
protection).

The emoji in front breaks the Conventional Commits spec (the message must start with the type):
standard tools such as `commitlint`, `release-please` or `semantic-release` do not recognise these
commits. If a project automates its changelog or versions, it needs their gitmoji variants or a
custom parser.

## What `node-tooling` contains

On top of the base layer. For command-line tools and libraries that Node runs straight from their
TypeScript sources, with no runtime dependencies. Unlike Angular, no generator creates the
project, so the template brings its base too.

| Path                                                                  | What it is                                                                                                                                                                                                                       |
| --------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `CLAUDE.md`                                                           | Project instructions skeleton: no runtime dependencies, exactly three pinned dev dependencies (`typescript`, `@types/node`, `prettier`), stack, commands, definition of done, agents                                             |
| `.claude/settings.json`                                               | The same common permissions as `web-angular`, the tool's own commands allowed, `--no-verify` denied, format hook and official plugins                                                                                            |
| `.claude/hooks/format.ts`                                             | After every edit: Prettier on the file. TypeScript run by Node; type errors are left to `npm run typecheck`                                                                                                                      |
| `.claude/rules/`                                                      | `typescript.md` (erasable syntax, `.ts` imports, `unknown` and validators), `tests.md` (`node:test`), `security/processes-and-files.md` (no shell, paths inside the working folder, no secrets in output) and `structure/app.md` |
| `.claude/agents/`                                                     | `node-dev`, `testing`, `code-reviewer` (read-only) and `docs`                                                                                                                                                                    |
| `package.json`, `tsconfig.json`, `.npmrc`                             | Scripts (`check` = format, types, tests), `engines`, the three dev dependencies; strict `tsconfig` with `erasableSyntaxOnly`; `ignore-scripts`, `save-exact`, `engine-strict`                                                    |
| `.prettierrc.json`, `.prettierignore`, `.gitignore`, `.gitattributes` | Formatting, ignores and LF line endings                                                                                                                                                                                          |
| `.githooks/`                                                          | `pre-commit` (gitleaks) and `pre-push` (refuses `main`, runs `npm run check`), activated with `npm run hooks`                                                                                                                    |
| `.github/`                                                            | CI (`npm run check` on Linux and Windows, Node 24 and 26; gitleaks; actionlint), actions pinned by SHA and binaries by SHA-256; Dependabot with a 7-day cooldown                                                                 |
| `bin/tool.ts`, `src/cli.ts`, `test/cli.test.ts`                       | A minimal CLI with its tests, so `npm run check` passes from the first commit                                                                                                                                                    |

Node does not strip types from files inside `node_modules`, so these tools are installed from their
repository (`git clone`, `npm link`); publishing one to npm needs a build step first.

## Apply a template to a project

Requirements on the PC: Git for Windows, the project's Node version, `gitleaks` on the `PATH` and,
for plugins, OpenSpec and the workflow, Claude Code, `openspec` and `anvil`. For the code graph in
medium and large projects, Graphify (Python, installed through `uv`).

```powershell
cd C:\Git\<project>
git switch -c chore/claude-harness

# 1. Dry run: shows what would be copied and what already exists, writes nothing
powershell -NoProfile -ExecutionPolicy Bypass -File C:\Git\claude-harness\scripts\apply-template.ps1 -Template <web-angular|node-tooling> -Target C:\Git\<project> -DryRun

# 2. Apply
powershell -NoProfile -ExecutionPolicy Bypass -File C:\Git\claude-harness\scripts\apply-template.ps1 -Template <web-angular|node-tooling> -Target C:\Git\<project>
```

The script:

- stops if the harness or the project has uncommitted changes, or if the project is on `main`;
- copies the template's files, then the base layer's files the template does not have, only
  where the project does not have them yet (never overwrites), and lists the ones that were
  already there;
- writes `.claude/template.json` with the template name and the harness commit;
- appends, if missing, `.claude/settings.local.json`, `CLAUDE.local.md` and `graphify-out/` to
  `.gitignore`, and `.claude/`, `.mcp.json` and `openspec/` to `.prettierignore` (Claude Code and
  OpenSpec write those files in their own format), plus, for `web-angular`, `.playwright-mcp/` and `.impeccable/` to
  both (output of browser and design tools, which would break `format:check`);
- lists what is left to do by hand for that template.

Then, by hand. For `web-angular`:

- In the knip configuration, `"ignoreFiles": [".claude/hooks/*.mjs"]` (knip also scans dot folders
  and would report the hook as an unused file).
- The first time Claude Code opens in the project, approve the MCP servers from `.mcp.json`.

For `node-tooling`:

- Fill in `package.json` (name, description, `bin`, repository) and **choose a licence with the
  user**: the `LICENSE` file and `"license"` in `package.json`. The template fixes none.
- In an existing project, delete the starter files it does not need (`bin/tool.ts`, `src/cli.ts`,
  `test/cli.test.ts`).
- `npm install` (creates `package-lock.json`; install scripts stay off), then `npm run hooks`.

For both:

1. Fill in `CLAUDE.md` and review `.claude/rules/`.
2. Official plugins at project scope (already listed in `enabledPlugins`; this downloads them):
   ```powershell
   claude plugin install typescript-lsp@claude-plugins-official --scope project
   claude plugin install security-guidance@claude-plugins-official --scope project
   claude plugin install frontend-design@claude-plugins-official --scope project  # web-angular only
   ```
3. `openspec init --tools claude`. It keeps the template's `openspec/config.yaml`; fill in its
   `context`. Risky work uses `/opsx:verify`, which the default `core` profile does not install:
   once per PC, `openspec config profile` (add `verify`), then `openspec update` in the project.
4. anvil, so the session briefing finds the project (the first two only if this PC does not have
   the plugin yet):
   ```powershell
   claude plugin marketplace add modular-forge/anvil-hq
   claude plugin install anvil@anvil-hq
   anvil project link
   ```
5. GitHub repository settings: merge commits only, the merge commit takes the PR title and
   description, and the branch is deleted after the merge:
   ```powershell
   gh api -X PATCH repos/<owner>/<repo> -F allow_merge_commit=true -F allow_squash_merge=false -F allow_rebase_merge=false -f merge_commit_title=PR_TITLE -f merge_commit_message=PR_BODY -F delete_branch_on_merge=true
   ```
6. Code graph, for medium and large projects (small ones can skip it). Once per PC, then in the
   project root:
   ```powershell
   uv tool install graphifyy==0.9.129   # the package name has two y; uv brings a Python 3.11-3.14
   graphify update .                    # first build: AST only, no model, no network
   ```
   From then on the SessionStart hook and Claude keep it current. Never run Graphify's installers
   in the project (`graphify install`, `graphify claude install`, `graphify hook install`).
7. `npm run check`, review `git status` and `git diff`, commit and open the PR.

## Bring template improvements into a project

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File C:\Git\claude-harness\scripts\template-changes.ps1 -Project C:\Git\<project>
```

It lists the commits that touch the template since the one recorded in `.claude/template.json` and
saves the diff to `%TEMP%`. In the project, on a branch, ask Claude Code to apply it with
adaptations (the script prints the request). After reviewing, `-Mark` records the new commit in
`template.json`.

## Improve a template

If something improved in a project is useful to every project, commit it here on its own, note it
in `CHANGELOG.md` and bring it to the other projects with `template-changes.ps1`. What every
template needs goes to `templates/base/`. Project-specific
content (domain, structure, decisions) stays in that project.

## Maintenance

- **Dependabot does not watch this.** The versions in `.mcp.json`, the vendored skills, and in
  `node-tooling` the dev dependencies in `package.json`, the action SHAs and the gitleaks and
  actionlint binaries in `ci.yml` are reviewed by hand (proposal: once a month). Rule: never `@latest`, never a version published less
  than 7 days ago.
- **Modern Web Guidance** is two pieces: the vendored `SKILL.md` and the npm CLI it runs with
  `npx` (the guides ship inside the npm package). Upstream writes `@latest` in `SKILL.md`; here it
  is replaced with the pinned version, which must match the `npx -y modern-web-guidance@<version>`
  rules in `settings.json`. Copy `SKILL.md` from the npm package of that same version, so its
  `--skill-version` matches the CLI. Its telemetry (it sends every search query to Google) is off
  through `"env": { "DISABLE_TELEMETRY": "1" }` in `settings.json`. The Google plugin is not used:
  it only adds auto-updates.
- **Graphify** is pinned to 0.9.129 in the setup step and `apply-template.ps1`; review it with the
  rest each month (PyPI `graphifyy`, at least 7 days old). Check that the commands in
  `.claude/rules/code-graph.md` and the `graphify` rules in `settings.json` still exist, and that
  `update` still makes no model calls. The open-source CLI sends no telemetry; the hosted MCP
  server (`api.graphify.com`) and semantic extraction are not used.
- **Chrome DevTools MCP sends nothing to Google:** it runs with `--no-usage-statistics` (usage
  statistics) and `--no-performance-crux` (otherwise performance traces send the page URLs to the
  CrUX API for field data, which a local dev server does not have anyway).
- **Native Windows only:** MCP servers start with `cmd /c npx …`. On Linux or macOS, drop `cmd` and
  `/c`.
- **claude.ai connectors are off in projects** (`"disableClaudeAiConnectors": true` in
  `.claude/settings.json`). Connectors added to the claude.ai account (mail, calendar, notes…) would
  otherwise load in every coding session: their server instructions take context on every turn, and
  a page opened with Playwright or Chrome DevTools could try to steer Claude towards them. A project
  that needs one adds it explicitly as an MCP server.
- **Claude Code cloud sessions** do not load the plugins enabled in the project's `settings.json`.
- **Plugins:** every enabled plugin adds its skill and agent descriptions to the context of every
  turn. Occasional ones (`claude-security`, `claude-code-setup`, `hookify`) are installed at user
  scope and enabled only when needed.
- **Scripts are ASCII only:** Windows PowerShell 5.1 reads `.ps1` files without a BOM as ANSI.

## Licence

claude-harness is under the [PolyForm Shield License 1.0.0](LICENSE): anyone may use it, also at
work and to build their own projects with its templates, but not to offer a product that competes
with it. It is source-available, not open source in the OSI sense. The vendored pieces below keep
their own licences. Outside contributions need a contributor licence agreement, so ask in an issue
before opening a pull request.

## Provenance and licences

| Piece                        | Source                                                                                                                                                         | Licence                                                     |
| ---------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------- |
| `skills/angular-developer`   | [`angular/skills`](https://github.com/angular/skills), commit `cc8825d628a800d87cab7d7c7971f9d7f5d5c259` (2026-12-01), unchanged                               | MIT (Google LLC), `LICENSE` from `angular/angular` included |
| `skills/accessibility`       | [`addyosmani/web-quality-skills`](https://github.com/addyosmani/web-quality-skills), commit `afa8da942115f2961fdbfa80807ea0b232ff6c00` (2026-08-24), unchanged | MIT (Addy Osmani), `LICENSE` included                       |
| `skills/modern-web-guidance` | npm package [`modern-web-guidance`](https://github.com/GoogleChrome/modern-web-guidance) 1.0.3 (2026-11-30), `SKILL.md` only, `@latest` replaced with `@1.0.3` | Apache-2.0 (Google), `LICENSE` included; guides CC-BY 4.0   |
| `rules/code-graph.md`        | Own, its Read section adapted from Graphify's `always_on/claude-md.md` ([`Graphify-Labs/graphify`](https://github.com/Graphify-Labs/graphify) 0.9.129)         | Apache-2.0 (the adapted text)                               |
| `hooks/lint.mjs`             | Own (derived from an earlier project's lint hook)                                                                                                              | —                                                           |
| `node-tooling` base and CI   | Own (derived from an earlier dependency-free tool)                                                                                                             | —                                                           |
| Agents                       | Own (structure started from `davila7/claude-code-templates`)                                                                                                   | —                                                           |

To update a vendored skill: pick the latest upstream commit that is at least 7 days old, copy the
folder unchanged, review the diff (it is text Claude will follow: look for odd instructions, new
URLs, install commands) and update this table and `CHANGELOG.md`.
