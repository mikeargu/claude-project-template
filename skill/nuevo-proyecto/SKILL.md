---
name: nuevo-proyecto
description: Configura Claude Code en el proyecto actual con la plantilla claude-project-template, o actualiza uno que ya la usa.
argument-hint: "[con memoria] [con Codex] [con evals] [explícame todo]"
disable-model-invocation: true
allowed-tools: Bash("${CLAUDE_SKILL_DIR}/estado.sh")
---

# Nuevo proyecto

Petición: $ARGUMENTS

Estado de esta carpeta:

!`"${CLAUDE_SKILL_DIR}/estado.sh"`

| Modo | Qué hacer |
|---|---|
| `detener` | Esta carpeta no es un proyecto, o no se puede leer. Dilo, pide abrir Claude en la carpeta correcta y termina. |
| `empezar` | Todavía no hay código. Sigue la guía, y en vez de inspeccionar el repo pregunta qué se va a construir, con qué tecnología y para quién. Lo que aún no esté decidido queda como `TODO`. |
| `configurar` | Hay código sin configuración para Claude. Sigue la guía completa. |
| `migrar` | Ya hay instrucciones para algún asistente. Sigue la guía y su sección "Migrating a repo", sin perder nada de lo que escribió la persona. |
| `actualizar` | Ya usa la plantilla. Ve a "Actualizar", más abajo. |

**La guía** es `AI_SETUP_INSTRUCTIONS.md`, en la carpeta de la plantilla. Léela entera y
síguela: `TEMPLATE` es la plantilla y `REPO` el proyecto.

- La plantilla está fuera del proyecto: antes de leerla, avisa de que Claude Code puede
  pedir permiso para esa carpeta.
- Si aparece `raíz del repo`, pregunta si quiere configurar esa raíz o solo esta
  subcarpeta antes de seguir.
- Si `git` es `no`, propón `git init`: la comprobación al terminar lo necesita.
- De la petición: "Codex" es `--codex` y "evals" es `--evals`. "Memoria" es
  `--vault-root <carpeta>`: notas fuera del proyecto, en una carpeta de Obsidian; pregunta
  cuál. Lo que la persona ya pidió no se vuelve a preguntar. Si pide que se lo expliques, usa
  palabras sencillas en cada paso y en cada pregunta.
- Escribe los archivos en el idioma de la persona.
- Antes de crear archivos, muestra la lista de `--dry-run` y espera un sí.

## Actualizar

1. Corre `<plantilla>/new-project.sh <proyecto> --upgrade --dry-run` y resume qué
   cambiaría. Con un sí, córrelo sin `--dry-run`.
2. Resuelve con la persona lo que salga en "Atención" y los archivos que ella modificó.
3. Si la petición añade algo que el proyecto no tiene (memoria, Codex, evals),
   `--upgrade` no lo instala. Corre la instalación normal con esa opción, primero con
   `--dry-run`: no toca lo que ya existe, pero vuelve a crear las reglas que la persona
   haya borrado, así que quítalas otra vez. Luego agrega a su `CLAUDE.md` lo que falte del
   bloque `agents` o `memory` de `<plantilla>/project/CLAUDE.md`.
4. Corre `.claude/scripts/check-config.sh`. Si quedan `TODO`, ofrece completarlos con la
   sección 5 de la guía.
