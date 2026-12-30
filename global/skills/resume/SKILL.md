---
name: resume
description: Carga el contexto reciente de un proyecto desde su memoria persistente. Úsalo al empezar a trabajar o cuando pregunten en qué quedó el proyecto o qué se hizo la última vez.
argument-hint: "[número de sesiones | tema]"
---

# Resume

Petición: $ARGUMENTS

1. **Ubica la memoria.** Usa la ruta que indica la sección "Memoria persistente (Obsidian)" del CLAUDE.md del repo. Si no existe, busca `~/Documents/Obsidian Vault/Areas/Work/Projects/<carpeta del repo>/`. Si tampoco existe, dilo y pregunta si la creas.
2. **Lee lo necesario.** `_index.md` completo; las entradas más recientes de `decisions.md`; y de `sessions.md`, las 3 últimas. El log puede ser muy largo: localiza las entradas con `grep -n '^## Sesión:'` y lee solo ese rango. Con un número, lee esa cantidad; con un tema, busca la palabra en todo el archivo.
3. **Contrasta con el repo.** Mira la rama, `git status` y los últimos commits. La memoria dice qué era cierto al escribirla; si el repo dice otra cosa, manda el repo y señala la diferencia.
4. **Resume en pocas líneas:** estado, última decisión relevante, pendientes `- [ ]` y el siguiente paso anotado. Pregunta en qué se trabaja hoy.
