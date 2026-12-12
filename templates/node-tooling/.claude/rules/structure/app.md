---
paths:
  - 'bin/**'
  - 'src/**'
  - 'scripts/**'
  - 'test/**'
---

<!--
node-tooling template: adapt the folder names and boundaries to this project, and keep the tree
in CLAUDE.md ("Project structure") in step with them.
-->

# Project structure

Where code goes and what may import what. The tree is in CLAUDE.md, "Project structure".

- **`bin/`**: thin entry points. They pass `process.argv` to `src/`, print the result or the
  error and set the exit code. No logic of their own.
- **`src/`**: one module per concern. Pure logic (parsing, rules, formatting) stays apart from
  I/O (files, processes, network) so it can be tested without touching the disk. No import
  cycles; `src/` never imports from `bin/`, `scripts/` or `test/`.
- **`test/`**: one `<module>.test.ts` per module in `src/`, plus shared helpers in
  `test/support.ts`. Fixtures are made up.
- **`scripts/`**: maintenance scripts for the repository (checks, releases). Run with `node`,
  never imported by `src/`.
- Formats the tool reads or writes are a public contract: a change to one updates its
  documentation, its validation and its tests together.
- Before creating a top-level folder that is not in this list, stop and ask; the structure is a
  decision of the project, recorded in OpenSpec.
