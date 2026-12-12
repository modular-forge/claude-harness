---
paths:
  - 'src/app/**'
---

<!--
web-angular template: adapt the folder names and boundaries to this project's src/app/, and keep
the tree in CLAUDE.md ("Project structure") in step with them.
-->

# Structure of `src/app/`

Where code goes and what may import what. The tree is in CLAUDE.md, "Project structure".

- **Feature folders** (`src/app/<feature>/`): one per page or section, with its components,
  routes, data and specs together. A feature never imports from another feature: what two
  features need moves to `shared/`.
- **`shared/`**: components, pipes, directives and types used by more than one feature. It never
  imports from a feature.
- **`core/`**: app-wide singletons (services `providedIn: 'root'`, interceptors, guards, models
  of the domain). No components that belong to one page.
- **App shell** (`app.ts`, `app.routes.ts`, layout): wires features together and stays thin;
  feature routes load lazily from their own folder. `app.config*.ts` is off limits (CLAUDE.md).
- Data that the site shows (projects, texts, links) lives in typed data files inside the feature
  that owns it, not in templates.
- Before creating a folder that is not in this list, stop and ask; the structure is a decision
  of the project, recorded in OpenSpec.
