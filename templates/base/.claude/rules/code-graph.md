<!-- claude-harness base layer, shared by every template. Loaded at launch (no `paths`). Inert
until the project builds its graph: small projects can skip it. The Read section is adapted from
graphify/always_on/claude-md.md in Graphify 0.9.129 (Graphify-Labs/graphify, Apache-2.0),
shortened and changed for this workflow. -->

# Code graph (Graphify)

When `graphify-out/graph.json` exists, the project has a code graph built by Graphify from its
source files (imports, calls, decorators, tests). It is local, AST only and ignored by git.

## Read

- Use the graph before your first Grep, search or source-file read for a question about the
  code, in the Explore step, `/opsx:explore` and `design.md`. Put this rule in every subagent
  prompt that explores code.
- Precise lookups print `file:line`: `graphify def NAME`, `graphify callers NAME` /
  `graphify callees NAME` (`--depth 3` for callers of callers), `graphify chain FROM TO`,
  `graphify importers FILE`, `graphify tests NAME`, `graphify outline FILE`. `callers` already
  cross-checks with rg: do not grep again to confirm.
- Broad questions: `graphify query "<question>"`, `graphify path "<A>" "<B>"`,
  `graphify explain "<concept>"`.
- Before changing or reviewing a file or symbol, `graphify affected "<file or symbol>"` lists what
  depends on it: the reach of the change, beyond the diff.
- Then read only the lines these commands point to. `graphify-out/GRAPH_REPORT.md` only for a
  broad architecture review.
- The graph holds code (`.ts`, `.js`, `.json`, `.yaml`, `.ps1`, `.sh`), not Markdown, HTML
  templates or styles: open those directly.

## Update

- A SessionStart hook runs `graphify update .` (incremental, no model calls), so the graph
  starts each session current.
- The main session runs `graphify update .` after a task or a group of tasks passes the
  definition of done. Subagents never run it: agents of a group share the working tree.

## Never

- `/graphify`, `--backend` or any semantic extraction: it sends files to a model.
  `GRAPHIFY_BACKEND=none` in `.claude/settings.json` blocks it.
- `graphify install`, `graphify claude install` or `graphify hook install`: they write absolute
  paths of this machine into `CLAUDE.md`, `.claude/settings.json` and the committed git hooks.
  The template already wires what is needed.
- The hosted MCP server (`api.graphify.com`): it sends the queries off this machine.
