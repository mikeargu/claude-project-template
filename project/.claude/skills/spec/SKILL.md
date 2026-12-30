---
name: spec
description: Convierte una idea en una spec corta y verificable en specs/, entrevistando a la persona.
argument-hint: <idea o problema>
disable-model-invocation: true
---

Escribe una spec para: $ARGUMENTS

La spec la va a leer otra sesión de Claude que no vio esta conversación, así que
todo lo que importe tiene que quedar escrito en ella.

1. Lee el código afectado antes de preguntar. No preguntes lo que el repo responde.
2. Entrevista con AskUserQuestion solo sobre lo que cambia el resultado: qué
   problema se resuelve, qué queda fuera, casos límite, cómo se sabrá que funciona.
   Propón una opción recomendada en cada pregunta.
3. Copia `${CLAUDE_SKILL_DIR}/template.md` a `specs/<AAAA-MM-DD>-<slug>.md` y rellénala.
   Cada criterio debe poder comprobarse con un comando o una acción concreta.
4. Si el cambio cabe en una frase y un archivo, dilo y propón hacerlo sin spec.

No implementes nada todavía. Termina con la ruta de la spec, las preguntas que
quedaron abiertas y esta sugerencia: abrir una sesión nueva con
"Implementa specs/<archivo>.md" para empezar con el contexto limpio.
