---
paths:
  - "src/app/api/**"
---
<!--
QUÉ PONER: reglas largas que solo importan en una zona del repo. Ajusta `paths:`
a esa zona. Este archivo NO se @importa: Claude Code lo carga solo al tocar un
archivo que coincide, así no paga contexto en cada sesión.
Borra este ejemplo si no lo necesitas, o crea más (db.md, ci.md...).
-->

# Reglas del API

- Validar todo input con un schema antes de usarlo.
- Comprobar sesión y permisos al inicio de cada handler (o en un middleware común).
- Respuestas de error sin detalles internos (sin stack, sin SQL).
- Verificar algoritmo y firma de los tokens; nunca aceptar `alg: none`.
- URLs de redirección validadas contra el origen propio.
