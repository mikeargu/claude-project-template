#!/usr/bin/env bash
set -uo pipefail
source "$(dirname "$0")/lib.sh"

fresh() { R="$WORK/$1"; new_repo "$R"; cp -R "$ROOT/project/." "$R/"; sed -i.bak '/AGENTS.md$/d; /{{MEMORY_DIR}}/d; s/{{PROJECT}}/X/' "$R/CLAUDE.md"; rm "$R/CLAUDE.md.bak" "$R/AGENTS.md"; }
check() { (cd "$R" && .claude/scripts/check-config.sh "$@" 2>&1); }

fresh limpio; out="$(check)"; expect_rc 0 "$?" "configuración sana: 0 errores"
expect_has "$out" "tokens  total" "informa el coste de contexto"
expect_has "$out" "TODO" "avisa de lo pendiente"
check --strict >/dev/null; expect_rc 1 "$?" "--strict falla con avisos"
expect_rc "" "$(check --quiet)" "--quiet no dice nada si no hay errores"

fails_with() { local out; out="$(check --quiet)"; expect_rc 1 "$?" "falla: $2"; expect_has "$out" "$1" "explica: $2"; }
fresh a; echo '{' > "$R/.claude/settings.json"; fails_with "JSON" "settings.json inválido"
fresh b; rm "$R/.claude/conventions/stack.md"; fails_with "stack.md" "import roto"
fresh c; echo x > "$R/.claude/conventions/huerfana.md"; fails_with "huerfana.md" "convención que nadie carga"
fresh d; rm "$R/.claude/hooks/guard-secrets.sh"; fails_with "guard-secrets.sh" "hook inexistente"
fresh e; chmod -x "$R/.claude/hooks/guard-secrets.sh"; fails_with "permiso" "hook sin permiso"
fresh f; echo '# A' > "$R/AGENTS.md"; fails_with "no importa @AGENTS.md" "AGENTS.md desconectado"
fresh g; printf '# A\n@.claude/x.md\n' > "$R/AGENTS.md"; fails_with "Codex no las expande" "imports en AGENTS.md"
fresh h; printf -- '---\nname: x\n---\nhola\n' > "$R/.claude/agents/x.md"; fails_with "description" "agente sin descripción"
fresh i; echo '{{SLUG}}' >> "$R/CLAUDE.md"; fails_with "placeholders" "placeholder sin rellenar"

warns_with() { local out; out="$(check)"; expect_has "$out" "$1" "avisa: $2"; }
fresh j; warns_with "src/app/api/**" "glob sin archivos"
mkdir -p "$R/src/app/api/x"; touch "$R/src/app/api/x/route.ts"; expect_not "$(check)" "src/app/api/**" "glob con archivos no avisa"
echo 'Ver `src/lib/borrado.ts`.' >> "$R/CLAUDE.md"; warns_with "src/lib/borrado.ts" "ruta que ya no existe"
printf -- '---\npaths: ["docs/**", "nada/*.ts"]\n---\nx\n' > "$R/.claude/rules/inline.md"; warns_with "nada/*.ts" "lee paths en una línea"
fresh k; for i in $(seq 220); do echo "- línea $i"; done >> "$R/CLAUDE.md"; warns_with "objetivo: < 200" "CLAUDE.md largo"
fresh l; printf '\n```\n@no/existe.md\n```\n<!--\n@tampoco/existe.md\n-->\n' >> "$R/CLAUDE.md"; check --quiet >/dev/null; expect_rc 0 "$?" "ignora imports en código y comentarios"

fresh m; jq '.hooks.PreToolUse[0].hooks[0].command = "bash \"$CLAUDE_PROJECT_DIR\"/.claude/hooks/guard-secrets.sh"' "$R/.claude/settings.json" > "$R/s" && mv "$R/s" "$R/.claude/settings.json"; chmod -x "$R/.claude/hooks/guard-secrets.sh"
check --quiet >/dev/null; expect_rc 0 "$?" "acepta un hook lanzado con bash"
fresh n; printf -- '---\r\nname: x\r\ndescription: y\r\n---\r\nhola\r\n' > "$R/.claude/agents/crlf.md"; check --quiet >/dev/null; expect_rc 0 "$?" "acepta archivos CRLF"
fresh o; printf -- '---\npaths: "src/**/*.{ts,tsx}"\n---\nx\n' > "$R/.claude/rules/llaves.md"; expect_not "$(check)" "llaves.md" "no parte los patrones con llaves"
fresh p; echo '{{MEMORY_DIR}}' >> "$R/CLAUDE.md"; fails_with "placeholders" "placeholder con guion bajo"

R="$ROOT/examples/acme-notes"; mkdir -p "$WORK/acme"; cp -R "$R/." "$WORK/acme/"; cp -R "$ROOT/project/.claude/scripts" "$ROOT/project/.claude/hooks" "$WORK/acme/.claude/"; R="$WORK/acme"; new_repo "$R"
out="$(check)"; expect_rc 0 "$?" "el ejemplo pasa sin errores"; expect_not "$out" "TODO" "el ejemplo está completo"
finish
