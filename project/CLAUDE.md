# {{PROJECT}}

<!-- Los comentarios como este no llegan a Claude: Claude Code los quita al cargar
     el archivo. Puedes dejarlos como guía para las personas.

     QUÉ PONER: 1–3 frases. Qué es, para quién, quién lo desarrolla y los términos
     propios que Claude debe conocer desde el inicio. -->
TODO: descripción en una o dos frases.

<!-- agents:start -->
@AGENTS.md
<!-- agents:end -->
<!-- Cada @import se carga completo en todas las sesiones. Aquí va solo lo que hace
     falta siempre; lo que importa en una zona del repo va en .claude/rules/. -->
@.claude/conventions/stack.md
@.claude/conventions/architecture.md
@.claude/conventions/code-style.md
@.claude/conventions/security.md

## Cómo se trabaja aquí
- "Listo" significa que `./scripts/verify.sh` termina en verde. Un hook lo corre al final si cambiaste código.
- Un trabajo con requisitos por definir o de varias sesiones empieza con una spec en `specs/` (`/spec`). Marca cada criterio solo cuando lo hayas comprobado. Un arreglo pequeño va directo.
- Pide aprobación antes de hacer push, tocar datos de producción, borrar datos o agregar una dependencia: son difíciles de deshacer. En lo demás elige la opción más sensata, sigue, y di qué elegiste.

## Trampas
<!-- QUÉ PONER: lo que parece un error pero es a propósito, y las correcciones que
     ya hiciste dos veces. Borra la sección si está vacía. -->
- TODO

<!-- memory:start -->
## Memoria persistente (Obsidian)
<!-- No cambies este título: el hook session-context y los skills /resume, /compress
     y /preserve lo buscan literalmente. -->
Este proyecto guarda memoria persistente en:
{{MEMORY_DIR}}/
- _index.md — estado y objetivo
- decisions.md — decisiones técnicas
- sessions.md — log de sesiones (más reciente arriba)
- reference/ — documentación técnica profunda
<!-- memory:end -->

# Compact instructions
Conserva las rutas completas de los archivos tocados, la spec en curso con el estado de cada criterio, lo que se intentó y no funcionó, y el siguiente paso.
