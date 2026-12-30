# Acme Notes

App web de notas colaborativas para equipos pequeños (2–50 personas). Cada equipo
es un *workspace*; las notas viven en *carpetas* y se comparten por enlace.
Desarrollada por Acme Labs (proyecto ficticio de ejemplo).

@.claude/conventions/stack.md
@.claude/conventions/architecture.md
@.claude/conventions/code-style.md
@.claude/conventions/security.md
@.claude/conventions/domain-model.md

## Cómo se trabaja aquí
- "Listo" significa que `./scripts/verify.sh` termina en verde. Un hook lo corre al final si cambiaste código.
- Un trabajo con requisitos por definir o de varias sesiones empieza con una spec en `specs/` (`/spec`). Marca cada criterio solo cuando lo hayas comprobado. Un arreglo pequeño va directo.
- Pide aprobación antes de hacer push, correr `pnpm db:migrate` contra algo que no sea la base local, borrar datos o agregar una dependencia: son difíciles de deshacer. En lo demás elige la opción más sensata, sigue, y di qué elegiste.

## Trampas
- El contenido de una nota se sanea al guardar, no al mostrar. No agregues un segundo saneado en el render: rompe los bloques de código.
- `share_links` no tiene clave foránea a `notes` a propósito: un enlace sobrevive a la papelera durante 30 días.
- Los tests de `src/actions/` usan una base por worker. Si fallan juntos y pasan solos, falta un `pnpm db:generate`, no hay una condición de carrera.

## Memoria persistente (Obsidian)
Este proyecto guarda memoria persistente en:
~/Documents/Obsidian Vault/Areas/Work/Projects/acme-notes/
- _index.md — estado y objetivo
- decisions.md — decisiones técnicas
- sessions.md — log de sesiones (más reciente arriba)
- reference/ — documentación técnica profunda

# Compact instructions
Conserva las rutas completas de los archivos tocados, la spec en curso con el estado de cada criterio, lo que se intentó y no funcionó, y el siguiente paso.
