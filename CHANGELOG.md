# Changelog

## web-angular 1.0.1 (2026-10-23)

- `.claude/settings.json`: `"disableClaudeAiConnectors": true`. The project opts out of the
  claude.ai connectors (mail, calendar, notes…): they are not needed to code, their server
  instructions take context on every turn, and they widen what a prompt injection from a browsed
  page could reach.

## web-angular 1.0.0 (2026-10-22)

First version, built from Dianto's harness and the portfolio decisions.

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
