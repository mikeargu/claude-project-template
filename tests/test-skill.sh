#!/usr/bin/env bash
# /nuevo-proyecto: elige bien qué hacer según la carpeta en la que se invoca.
set -uo pipefail
source "$(dirname "$0")/lib.sh"
export HOME="$WORK/home"; mkdir -p "$HOME/.claude/skills"; unset CLAUDE_CONFIG_DIR
ln -s "$ROOT/skill/nuevo-proyecto" "$HOME/.claude/skills/nuevo-proyecto"
STATE="$HOME/.claude/skills/nuevo-proyecto/estado.sh"

# expect_mode <esperado> <carpeta> <nombre>
expect_mode() { expect_rc "modo: $1" "$(cd "$2" && "$STATE" | grep '^modo:')" "$3"; }

R="$WORK/Vacio Nuevo"; mkdir "$R"
expect_mode empezar "$R" "carpeta vacía: empezar"
out="$(cd "$R" && "$STATE")"; expect_rc 0 "$?" "termina bien"
expect_has "$out" "plantilla: $ROOT" "encuentra la plantilla a través del enlace"
expect_has "$out" "proyecto: $R" "respeta espacios en la ruta"
expect_has "$out" "git: no" "avisa si falta git init"
new_repo "$R"; echo '# hola' > "$R/README.md"; touch "$R/.gitignore" "$R/LICENSE" "$R/.DS_Store"
expect_mode empezar "$R" "repo recién creado en GitHub (README, LICENSE): empezar"
expect_has "$(cd "$R" && "$STATE")" "git: sí" "detecta git"

echo '{}' > "$R/package.json"; expect_mode configurar "$R" "proyecto con código y sin configuración: configurar"
mkdir "$R/.claude"; echo '{}' > "$R/.claude/settings.local.json"; expect_mode configurar "$R" "settings.local.json no cuenta como configuración"
for f in CLAUDE.md CLAUDE.local.md AGENTS.md GEMINI.md .windsurfrules .github/copilot-instructions.md .cursor/rules/a.mdc \
  .claude/CLAUDE.md .claude/settings.json .claude/commands/x.md .claude/agents/x.md .claude/skills/x/SKILL.md; do
  M="$(mktemp -d "$WORK/migrar.XXXXXX")"; mkdir -p "$M/$(dirname "$f")"; echo x > "$M/$f"
  expect_mode migrar "$M" "con $f: migrar"
done
"$ROOT/new-project.sh" "$R" vacio >/dev/null; expect_mode actualizar "$R" "ya usa la plantilla: actualizar"

expect_mode detener "$HOME" "carpeta personal: detener"
expect_mode detener / "raíz del disco: detener"
echo x > "$HOME/.claude/CLAUDE.md"; expect_mode detener "$HOME/.claude" "configuración personal: detener"
mkdir -p "$WORK/conf/agents"; expect_rc "modo: detener" "$(cd "$WORK/conf/agents" && CLAUDE_CONFIG_DIR="$WORK/conf" "$STATE" | grep '^modo:')" "CLAUDE_CONFIG_DIR: detener"
C="$WORK/cerrada"; mkdir "$C"; echo '{}' > "$C/package.json"; chmod 111 "$C"
if [[ -r "$C" ]]; then ok "carpeta sin permiso de lectura (omitida: eres root)"; else expect_mode detener "$C" "carpeta sin permiso de lectura: detener"; fi
chmod 755 "$C"
new_repo "$WORK/Mayus"
if [[ -d "$WORK/mayus" ]]; then expect_not "$(cd "$WORK/mayus" && "$STATE")" "raíz del repo" "la misma carpeta con otras mayúsculas no es una subcarpeta"; fi
expect_mode detener "$ROOT" "la propia plantilla: detener"
expect_mode detener "$ROOT/project/.claude" "dentro de la plantilla: detener"
mkdir -p "$R/packages/web"; echo '{}' > "$R/packages/web/package.json"
expect_has "$(cd "$R/packages/web" && "$STATE")" "raíz del repo: $R" "en una subcarpeta avisa cuál es la raíz"
expect_not "$(cd "$R" && "$STATE")" "raíz del repo" "en la raíz no avisa"

skill="$(cat "$ROOT/skill/nuevo-proyecto/SKILL.md")"
expect_has "$skill" "disable-model-invocation: true" "solo se activa cuando la invocas"
for mode in detener empezar configurar migrar actualizar; do expect_has "$skill" "\`$mode\`" "SKILL.md explica el modo $mode"; done
finish
