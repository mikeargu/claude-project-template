---
name: preserve
description: Guarda un dato permanente del proyecto (convención, decisión de arquitectura, referencia) en el lugar donde se va a leer. Úsalo cuando digan "recuerda esto siempre", "esto es una convención" o "documenta esta decisión".
---

# Preserve

1. **Elige un solo destino.** Lo que está en dos sitios termina contradiciéndose.

| Qué es | Dónde va |
|---|---|
| Regla que Claude debe seguir en este repo | `.claude/conventions/<tema>.md`, o `.claude/rules/` si solo aplica a una zona |
| Algo que nunca debe pasar | propón un permiso o un hook en `.claude/settings.json`, no prosa |
| Decisión con alternativas descartadas | entrada con fecha en `decisions.md` de la memoria |
| Ruta, enlace o comando de consulta | `_index.md`, sección "Referencia rápida" |
| Preferencia que vale para todos tus proyectos | `~/.claude/CLAUDE.md` |

2. **Comprueba si ya existe.** Si hay algo sobre el mismo punto, actualízalo en vez de agregar una segunda versión, y muestra el antes y el después. En `decisions.md` no reescribas: agrega la nueva y marca la anterior como "Reemplazada por <fecha>".
3. Escribe la regla con su razón, en una o dos líneas.
4. Si `_index.md` pasa de unas 200 líneas, propón mover lo antiguo a `reference/`. Hazlo solo si lo aprueban.
