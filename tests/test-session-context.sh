#!/usr/bin/env bash
set -uo pipefail
source "$(dirname "$0")/lib.sh"
HOOK="$ROOT/project/.claude/hooks/session-context.sh"
R="$WORK/repo"; V="$WORK/Mi Vault/app"; mkdir -p "$R" "$V"
printf '# X\n\n## Memoria persistente (Obsidian)\nEste proyecto guarda memoria persistente en:\n%s/\n- _index.md\n' "$V" > "$R/CLAUDE.md"
cat > "$V/sessions.md" <<'MD'
---
type: session
---
<!--
## Sesión: YYYY-MM-DD HH:MM — <tema-corto>
**Pendientes**
- [ ] ejemplo-del-comentario
-->
## Sesión: 2026-12-28 10:00 — login

**Quick Reference**
- Temas: auth
- Siguiente paso: probar magic link

**Decisiones tomadas**
- detalle-largo-que-no-va

**Pendientes**
- [ ] cerrar issue

---
## Sesión: 2026-12-01 10:00 — vieja

**Quick Reference**
- Temas: tema-viejo
MD
out="$(CLAUDE_PROJECT_DIR="$R" "$HOOK" </dev/null)"; expect_rc 0 "$?" "termina bien"
expect_has "$out" "probar magic link" "incluye el siguiente paso"
expect_has "$out" "cerrar issue" "incluye pendientes"
expect_not "$out" "detalle-largo" "omite el detalle"
expect_not "$out" "tema-viejo" "solo la última sesión"
expect_not "$out" "ejemplo-del-comentario" "ignora el ejemplo comentado"
rm "$V/sessions.md"
out="$(CLAUDE_PROJECT_DIR="$R" "$HOOK" </dev/null)"; expect_rc 0 "$?" "sin log no falla"
expect_rc "" "$out" "sin log no agrega contexto"
echo '# X' > "$R/CLAUDE.md"; CLAUDE_PROJECT_DIR="$R" "$HOOK" </dev/null; expect_rc 0 "$?" "sin vault no falla"
finish
