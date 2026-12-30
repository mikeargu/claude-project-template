---
estado: aprobada
fecha: 2026-11-12
---
# Papelera de notas

## Problema
Borrar una nota es definitivo. Soporte recibe cada semana peticiones de recuperar
notas borradas por error, y hoy solo se puede restaurando un respaldo completo.

## Fuera de alcance
- Papelera de carpetas y de workspaces.
- Restaurar varias notas a la vez.

## Criterios de aceptación
- [x] Dado un `editor`, cuando borra una nota, entonces desaparece de la lista y aparece en la papelera. Se comprueba con: `pnpm test src/actions/notes`
- [x] Dado un `viewer`, cuando llama a `deleteNote`, entonces recibe `{ ok: false }` y la nota no cambia. Se comprueba con: `pnpm test src/actions/notes`
- [ ] Dada una nota en la papelera, cuando un `editor` la restaura, entonces vuelve a su carpeta con el mismo contenido. Se comprueba con: `pnpm test:e2e trash`
- [ ] Dada una nota borrada hace más de 30 días, cuando corre la limpieza, entonces se elimina de la base. Se comprueba con: `pnpm test src/lib/db/cleanup`

## Casos límite
- La carpeta original ya no existe → la nota se restaura en la raíz del workspace.
- La nota tenía un enlace compartido → el enlace responde 404 mientras está en la papelera y vuelve al restaurar.

## Contexto para quien implementa
- Empieza en `src/lib/db/schema.ts` y `src/actions/notes.ts`.
- Se usa una columna `deleted_at`, no una tabla aparte: los permisos y la búsqueda ya filtran sobre `notes`.
- Las notas en la papelera cuentan para el límite de 100 del plan `free`.

## Preguntas abiertas
- [ ] ¿Avisar por correo antes de la eliminación definitiva? (no bloquea)

## Avance
- 2026-11-13: borrado y permisos listos. Filtrar `deleted_at` en cada query se olvidaba en la búsqueda; ahora todo pasa por `activeNotes()`. Siguiente: la acción `restoreNote`.
