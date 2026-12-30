# Instrucciones para {{PROJECT}}

<!-- Para Codex y otros agentes que leen AGENTS.md. Solo se instala con --codex.
     - Claude lo recibe por la línea @AGENTS.md de CLAUDE.md. (Claude Code también lee
       AGENTS.md solo, pero únicamente cuando NO existe un CLAUDE.md.)
     - Aquí no van líneas @ruta: Codex no las expande. Nombra los archivos con "lee X".
     - Codex sí ve este comentario; bórralo al terminar. -->

## Antes de tocar código

Lee los archivos que correspondan al cambio:

- `.claude/conventions/stack.md` y `.claude/conventions/code-style.md`: cualquier cambio de código.
- `.claude/conventions/architecture.md`: datos, módulos nuevos o dependencias entre capas.
- `.claude/conventions/security.md`: auth, secretos, variables de entorno o permisos.
- `.claude/rules/design-system.md`: pantallas y estilos.
- `.claude/rules/api.md`: endpoints.
- `.claude/rules/ci.md`: workflows y dependencias.

## Reglas operativas

<!-- QUÉ PONER: invariantes que ningún agente puede romper. -->
- TODO: p. ej. "todo acceso a datos pasa por `src/lib/db/`".
- Desarrollo y pruebas usan datos aislados, nunca los de producción.
- Un cambio está listo cuando `./scripts/verify.sh` termina en verde.
