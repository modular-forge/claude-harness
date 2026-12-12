---
paths:
  - 'src/server.ts'
  - 'src/main.server.ts'
  - 'src/app/**/*.server.ts'
  - 'server/**'
---

# Server-side rendering and server code

This code runs on Node for every request (SSR) or at build time (prerender).

- Never read secrets into anything that reaches the browser: rendered HTML, `TransferState`,
  response headers or logs.
- Treat every request value (URL, query, headers, cookies, body) as untrusted: validate it, never
  build file paths, redirects or HTML from it unchecked. Redirects only to known paths.
- Security headers on responses: `Content-Security-Policy`, `Strict-Transport-Security`,
  `X-Content-Type-Options: nosniff`, `Referrer-Policy`, `frame-ancestors` (or
  `X-Frame-Options`). Set them in one place, here or in the hosting config, and say which.
- No stack traces or internal errors in responses; log them without personal data.
- Prerendered pages must not depend on the request (no per-user content in static HTML).
