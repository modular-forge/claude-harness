#!/usr/bin/env node
// Claude Code SessionStart hook: bring the Graphify code graph up to date.
// Template: modular-forge/claude-harness, templates/base (shared by every template).
//
// Wired from .claude/settings.json (hooks.SessionStart, matcher startup|resume).
// Does nothing until the project has built its graph once (graphify-out/graph.json), so small
// projects that skip Graphify pay nothing. Otherwise runs `graphify update .`: incremental (only
// files whose content changed are re-extracted), AST only, no model calls, no network.
// The graph is not committed, so this hook, and the main session after each task
// (.claude/rules/code-graph.md), are what keep it current after pulls and branch switches.
// Always exits 0: a missing or failing graphify must not block the session. Stdout of a
// SessionStart hook reaches Claude, so it only prints when the graph may be stale.
// Runs graphify with shell:false, so Windows paths with spaces are safe.

import { spawnSync } from 'node:child_process';
import { existsSync } from 'node:fs';
import path from 'node:path';

const projectDir = process.env.CLAUDE_PROJECT_DIR || process.cwd();
const TIMEOUT_MS = 150_000;

if (!existsSync(path.join(projectDir, 'graphify-out', 'graph.json'))) process.exit(0);

const res = spawnSync('graphify', ['update', '.'], {
  cwd: projectDir,
  encoding: 'utf8',
  timeout: TIMEOUT_MS,
  env: { ...process.env, GRAPHIFY_BACKEND: 'none', GRAPHIFY_NO_TIPS: '1' },
});

if (res.error?.code === 'ENOENT') {
  process.stdout.write(
    'graphify is not installed on this machine: the code graph in graphify-out/ may be stale. ' +
      'Tell the user (setup in the claude-harness README).\n',
  );
} else if (res.error || (res.status ?? 0) !== 0) {
  const out = `${res.stdout || ''}${res.stderr || ''}`.trim().split('\n').slice(-5).join('\n');
  process.stdout.write(
    `graphify update failed: the code graph in graphify-out/ may be stale.\n${out}\n`,
  );
}
process.exit(0);
