# Instrucciones para {{PROJECT}}

<!--
Opcional: úsalo solo si Codex (u otro agente que lea AGENTS.md) también trabaja en
este repo. Codex lee AGENTS.md; Claude Code NO lo lee solo, solo a través de
la línea de import en CLAUDE.md. Pon aquí todo lo común y deja CLAUDE.md así:

    @AGENTS.md
    @.claude/conventions/stack.md
    @.claude/conventions/...          ← los @imports se quedan en CLAUDE.md

    ## Memoria persistente (Obsidian)
    ...

NO pongas líneas `@ruta` en este archivo: Codex no las expande, las ve como texto.
Para Codex, nombra los archivos con una instrucción explícita de leerlos (abajo).

Si no usas Codex, borra este archivo.
-->

TODO: qué es el proyecto en una frase.

## Antes de tocar código

Las convenciones del proyecto viven en `.claude/conventions/`. Léelas según el cambio:

1. `stack.md` y `architecture.md` — cambios de stack, datos o arquitectura.
2. `code-style.md` — cualquier cambio de código.
3. `design-system.md` — cambios de pantallas, interacción o estilo.
4. `security.md` — auth, secretos, API, CI o dependencias.

## Reglas operativas

<!-- QUÉ PONER: invariantes que ningún agente puede romper. -->
- TODO: p. ej. "todo acceso a datos pasa por `src/lib/db/`".
- Desarrollo, pruebas y fixtures usan datos aislados; nunca apuntes scripts a producción.
- Nunca hardcodees rutas, repos ni tokens: van por variables de entorno.

## Comandos

- `pnpm dev` — TODO
- `pnpm test`, `pnpm typecheck`, `pnpm lint` — validación del proyecto.
