---
paths:
  - ".github/workflows/**"
  - "package.json"
  - "pyproject.toml"
---
<!-- Ajusta `paths:` a tu CI y a tu manifiesto. -->

# CI y dependencias

- Actions de terceros fijadas a un SHA completo, con la versión en un comentario: un tag se puede mover.
- `permissions: contents: read` al nivel del workflow; cada job pide lo que necesite de más.
- El CI corre `./scripts/verify.sh`, el mismo comando que en local.
- Un solo lockfile, en la raíz. Las dependencias nuevas se aprueban antes de instalarlas.
- Versión exacta en: TODO dependencias críticas
