---
paths:
  - ".github/workflows/**"
  - "package.json"
---
# CI y dependencias

- Actions de terceros fijadas a un SHA completo, con la versión en un comentario: un tag se puede mover.
- `permissions: contents: read` al nivel del workflow; cada job pide lo que necesite de más.
- El CI corre `./scripts/verify.sh`, el mismo comando que en local, y después `pnpm test:e2e`.
- `pnpm audit --prod --audit-level=moderate` en cada PR.
- Versión exacta (sin `^`) en `next`, `next-auth` y `drizzle-orm`.
