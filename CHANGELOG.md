# Changelog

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

First version, built from Dianto's harness and the decisions of an earlier web project.

- Starter `CLAUDE.md` (under 200 lines, with placeholders to fill in). Everything written to the
  repository is in English; Claude talks to the user in Spanish.
- Path-scoped rules: `angular.md`, `styles.md`, `tests.md`.
- Subagents: `angular-dev`, `ux-ui`, `testing`, `code-reviewer` (read-only), `docs`. Models by
  alias (`sonnet`, `haiku`), no pinned model IDs.
- `PostToolUse` hook (`.claude/hooks/lint.mjs`): Prettier plus ESLint or Stylelint on the edited
  file.
- Permissions: Dianto's deny list, extended and repeated for PowerShell; reading `.env` files and
  the user's credentials is denied.
- Pinned MCP servers: `ng mcp`, `@playwright/mcp@0.0.83`, `chrome-devtools-mcp@1.10.1`.
- Skills: `angular-developer` (angular/skills `d34ef97`), `accessibility`
  (addyosmani/web-quality-skills `afa8da9`), `session-context-log`.
- `.husky/pre-commit` running gitleaks.
- Scripts `apply-template.ps1` and `template-changes.ps1`.
