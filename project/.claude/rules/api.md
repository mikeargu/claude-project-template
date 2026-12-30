---
paths:
  - "src/app/api/**"
---
<!--
QUÉ PONER: reglas que solo importan en una zona del repo. Ajusta `paths:` a esa zona.
Este archivo no se importa en CLAUDE.md: Claude Code lo carga al tocar un archivo que
coincide. Bórralo si no hay API, o crea más (db.md, jobs.md...).
-->

# Reglas del API

- Validar la entrada con un schema antes de usarla.
- Comprobar sesión y permisos al inicio de cada handler o en un middleware común.
- Errores sin detalles internos (ni stack ni SQL).
- Tokens: fijar el algoritmo esperado y verificar la firma.
- Redirecciones: solo a URLs del propio origen.
