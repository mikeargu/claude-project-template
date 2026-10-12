# CLAUDE.md

## Proyecto

<!-- QUÉ PONER: 1–3 frases. Qué es, para quién, quién lo desarrolla, y cualquier
     término propio que Claude deba conocer desde el inicio.
     Ejemplo: "Acme Notes — app web de notas colaborativas para equipos pequeños.
     Desarrollado por Acme Labs." -->
{{PROJECT}} — TODO: descripción en una o dos frases.

<!-- Cada @import se inserta completo en TODAS las sesiones.
     Borra los que no apliquen y agrega los propios del proyecto. -->
@.claude/conventions/stack.md
@.claude/conventions/architecture.md
@.claude/conventions/code-style.md
@.claude/conventions/design-system.md
@.claude/conventions/security.md

## Memoria persistente (Obsidian)
<!-- No cambies este título: /resume, /compress y /preserve lo buscan literalmente.
     Ajusta la ruta si tu vault vive en otro sitio. -->
Este proyecto guarda memoria persistente en:
~/Documents/Obsidian Vault/Areas/Work/Projects/{{SLUG}}/
- _index.md — estado y objetivo
- decisions.md — decisiones técnicas
- sessions.md — log de sesiones (más reciente arriba)
- reference/ — documentación técnica profunda

Al correr /resume, /compress o /preserve en este repo, usa esa ruta.
