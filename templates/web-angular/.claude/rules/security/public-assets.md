---
paths:
  - 'public/**'
  - 'src/assets/**'
---

# Public assets

Every file here is served as is, to anyone, at a predictable URL.

- Only what is meant to be published. No drafts, backups, exports, private documents or files
  with personal data that the user has not decided to publish.
- Photos: strip metadata (EXIF, GPS location) before adding them.
- Scripts here skip the Angular build and the sanitizer: keep them minimal, with no third-party
  code, and reference them from `index.html` only when the design needs it before Angular boots.
- No source maps, `.env` files or configuration files.
- Images: modern formats (AVIF or WebP) with explicit dimensions where used; fonts self-hosted,
  `woff2`.
