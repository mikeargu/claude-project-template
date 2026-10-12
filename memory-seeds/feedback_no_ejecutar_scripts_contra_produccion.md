---
name: feedback-no-ejecutar-scripts-contra-produccion
description: Los scripts que escriben en producción los ejecuta el usuario; Claude prepara el comando y verifica después
metadata:
  type: feedback
---

Cualquier script apuntado a producción lo corre el usuario.

**Why:** que Claude razone que una ruta es inocua no basta; el coste de
equivocarse lo paga el usuario. Encaja con [[feedback-no-commit-push]]: las
acciones con efecto sobre lo suyo las dispara él.

**How to apply:**
- No ejecutar scripts que escriban en producción, aunque el camino concreto sea
  de solo lectura. Preparar el comando y pasárselo.
- No mezclar una comprobación inocua (typecheck, tests) con uno de esos scripts
  en el mismo comando.
- Verificar el resultado después por una vía de solo lectura.
- Contra entornos de **test** sí, cuando lo pide explícitamente.
