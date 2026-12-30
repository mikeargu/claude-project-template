#!/usr/bin/env bash
set -uo pipefail
source "$(dirname "$0")/lib.sh"
export HOME="$WORK/home"; mkdir -p "$HOME"; unset CLAUDE_CONFIG_DIR
NEW="$ROOT/new-project.sh"
snapshot() { (cd "$1" && find . -path ./.git -prune -o -type f -print0 | sort -z | xargs -0 cksum); }

# --- instalación básica
R="$WORK/My App"; new_repo "$R"
out="$("$NEW" "$R" my-app --dry-run)"; expect_rc 0 "$?" "dry-run termina bien"
expect_rc "" "$(find "$R" -mindepth 1 -maxdepth 1 ! -name .git)" "dry-run no escribe nada"
"$NEW" "$R" my-app >/dev/null; expect_rc 0 "$?" "instala en carpeta con espacios"
for f in CLAUDE.md REVIEW.md .worktreeinclude .gitignore scripts/verify.sh .claude/settings.json .claude/rules/design-system.md .claude/skills/spec/template.md .claude/.template-manifest; do
  [[ -f "$R/$f" ]] && ok "crea $f" || bad "crea $f"
done
for f in .claude/hooks/guard-secrets.sh .claude/scripts/check-config.sh scripts/verify.sh; do [[ -x "$R/$f" ]] && ok "ejecutable: $f" || bad "ejecutable: $f"; done
[[ ! -e "$R/AGENTS.md" ]] && ok "sin --codex no hay AGENTS.md" || bad "sin --codex no hay AGENTS.md"
md="$(cat "$R/CLAUDE.md")"
expect_has "$md" "# My App" "rellena el nombre"
expect_not "$md" "{{" "no quedan placeholders"
expect_not "$md" "@AGENTS.md" "sin --codex no importa AGENTS.md"
expect_not "$md" "Memoria persistente" "sin --vault quita la sección de memoria"
expect_not "$md" ":start -->" "no quedan marcadores"
[[ ! -d "$HOME/.claude" ]] && ok "no toca ~/.claude" || bad "no toca ~/.claude"
(cd "$R" && .claude/scripts/check-config.sh >/dev/null 2>&1); expect_rc 0 "$?" "recién instalado pasa check-config"

before="$(snapshot "$R")"; "$NEW" "$R" my-app >/dev/null
expect_rc "$before" "$(snapshot "$R")" "instalar dos veces no cambia nada"

# --- vault, codex, evals
R="$WORK/full"; new_repo "$R"; V="$WORK/Vault & Notas|x"
"$NEW" "$R" full --vault-root "$V" --codex --evals >/dev/null; expect_rc 0 "$?" "instala con todas las opciones"
expect_has "$(cat "$R/CLAUDE.md")" "$V/full/" "escribe la ruta del vault aunque tenga caracteres raros"
expect_has "$(cat "$R/CLAUDE.md")" "@AGENTS.md" "--codex importa AGENTS.md"
[[ -f "$V/full/sessions.md" && -f "$R/evals/run.sh" ]] && ok "crea vault y evals" || bad "crea vault y evals"
(cd "$R" && .claude/scripts/check-config.sh --quiet); expect_rc 0 "$?" "variante completa pasa check-config"
R="$WORK/tilde"; new_repo "$R"; "$NEW" "$R" tilde --vault >/dev/null
expect_has "$(cat "$R/CLAUDE.md")" "~/Documents/Obsidian Vault/Areas/Work/Projects/tilde/" "el vault por defecto se escribe con ~"

# --- no sobrescribe
R="$WORK/exist"; new_repo "$R"; echo "mio" > "$R/CLAUDE.md"; printf 'node_modules\n!.env.example\n' > "$R/.gitignore"
out="$("$NEW" "$R" exist)"
expect_rc "mio" "$(cat "$R/CLAUDE.md")" "respeta un CLAUDE.md existente"
expect_has "$out" "CLAUDE.md" "avisa de lo que no tocó"
expect_rc 1 "$(grep -c '^node_modules$' "$R/.gitignore")" "conserva .gitignore"
git -C "$R" check-ignore -q .env.local; expect_rc 0 "$?" ".gitignore ignora .env.local"
git -C "$R" check-ignore -q .env.example; expect_rc 1 "$?" ".gitignore no ignora .env.example"
R="$WORK/ign"; new_repo "$R"; echo '.claude/' > "$R/.gitignore"
expect_has "$("$NEW" "$R" ign 2>&1)" "ignora .claude" "avisa si .gitignore tapa .claude/"

# --- upgrade
R="$WORK/up"; new_repo "$R"; "$NEW" "$R" up >/dev/null
guard="$R/.claude/hooks/guard-secrets.sh"; ctx="$R/.claude/hooks/session-context.sh"; names="$R/.claude/scripts/env-names.sh"
echo '# version vieja del template' > "$guard"
hash="$(git hash-object --no-filters "$guard")"
sed -i.bak -E "s|^[0-9a-f]+  .claude/hooks/guard-secrets.sh|$hash  .claude/hooks/guard-secrets.sh|" "$R/.claude/.template-manifest"; rm "$R/.claude/.template-manifest.bak"
echo '# cambio mio' >> "$ctx"; rm "$names"; echo "contenido propio" > "$R/CLAUDE.md"
out="$("$NEW" "$R" --upgrade --dry-run)"; expect_has "$(cat "$guard")" "version vieja" "upgrade --dry-run no escribe"
out="$("$NEW" "$R" --upgrade)"; expect_rc 0 "$?" "upgrade termina bien"
cmp -s "$guard" "$ROOT/project/.claude/hooks/guard-secrets.sh" && ok "actualiza lo que no tocaste" || bad "actualiza lo que no tocaste"
[[ -x "$guard" ]] && ok "conserva permiso de ejecución" || bad "conserva permiso de ejecución"
expect_has "$(tail -1 "$ctx")" "cambio mio" "respeta lo que modificaste"
expect_has "$out" "session-context.sh" "lista lo que modificaste"
[[ -f "$names" ]] && ok "repone archivos que faltan" || bad "repone archivos que faltan"
expect_rc "contenido propio" "$(cat "$R/CLAUDE.md")" "upgrade no toca tu contenido"
R="$WORK/viejo"; new_repo "$R"; mkdir -p "$R/.claude"; echo '{}' > "$R/.claude/settings.json"; echo x > "$R/CLAUDE.md"
out="$("$NEW" "$R" --upgrade)"; expect_has "$out" "settings.json no conecta" "proyecto anterior: avisa que faltan hooks"
expect_rc '{}' "$(cat "$R/.claude/settings.json")" "proyecto anterior: no toca settings.json"

# --- global
"$NEW" --global >/dev/null; expect_rc 0 "$?" "--global termina bien"
[[ -f "$HOME/.claude/CLAUDE.md" && -f "$HOME/.claude/skills/resume/SKILL.md" ]] && ok "--global instala preferencias y skills" || bad "--global instala preferencias y skills"
echo propio > "$HOME/.claude/CLAUDE.md"; "$NEW" --global >/dev/null
expect_rc propio "$(cat "$HOME/.claude/CLAUDE.md")" "--global no sobrescribe"

# --- skill /nuevo-proyecto
L="$HOME/.claude/skills/nuevo-proyecto"
"$NEW" --skill --dry-run >/dev/null; [[ ! -e "$L" ]] && ok "--skill --dry-run no escribe" || bad "--skill --dry-run no escribe"
out="$("$NEW" --skill)"; expect_rc 0 "$?" "--skill termina bien"
expect_has "$out" "/nuevo-proyecto" "--skill explica cómo usarla"
expect_rc "$ROOT/skill/nuevo-proyecto" "$(cd -P "$L" 2>/dev/null && pwd)" "la skill apunta a la plantilla: git pull la actualiza"
expect_rc "$ROOT" "$(cd -P "$L" 2>/dev/null && cd ../.. && pwd)" "desde la skill se llega a la plantilla"
"$NEW" --skill >/dev/null; expect_rc 0 "$?" "--skill se puede repetir"
[[ ! -e "$ROOT/skill/nuevo-proyecto/nuevo-proyecto" ]] && ok "repetir --skill no crea enlaces dentro de la plantilla" || bad "repetir --skill no crea enlaces dentro de la plantilla"
rm "$L"; ln -s "$WORK/plantilla-vieja/skill/nuevo-proyecto" "$L"; "$NEW" --skill >/dev/null
expect_rc "$ROOT/skill/nuevo-proyecto" "$(readlink "$L")" "si moviste la plantilla, --skill corrige el enlace"
rm "$L"; ln -s "$WORK/otra-cosa" "$L"; out="$("$NEW" --skill 2>&1)"; expect_rc 1 "$?" "--skill avisa si el enlace es de otra cosa"
expect_rc "$WORK/otra-cosa" "$(readlink "$L")" "--skill no cambia un enlace ajeno"
mkdir -p "$WORK/dot/skill/nuevo-proyecto"; echo mia > "$WORK/dot/skill/nuevo-proyecto/SKILL.md"
rm "$L"; ln -s "$WORK/dot/skill/nuevo-proyecto" "$L"; "$NEW" --skill >/dev/null 2>&1; expect_rc 1 "$?" "--skill avisa si el enlace lleva a una skill tuya con la misma ruta"
expect_rc "$WORK/dot/skill/nuevo-proyecto" "$(readlink "$L")" "--skill no desconecta una skill tuya"
rm "$L"; mkdir -p "$L"; echo mia > "$L/SKILL.md"; out="$("$NEW" --skill 2>&1)"; expect_rc 1 "$?" "--skill avisa si ya tienes una skill con ese nombre"
expect_rc mia "$(cat "$L/SKILL.md")" "--skill no sobrescribe tu skill"
expect_has "$out" "$HOME/.claude/skills/nuevo-proyecto" "--skill dice cuál es la carpeta en conflicto"
mkdir -p "$WORK/conf"; CLAUDE_CONFIG_DIR="$WORK/conf" "$NEW" --skill >/dev/null; [[ -f "$WORK/conf/skills/nuevo-proyecto/SKILL.md" ]] && ok "--skill respeta CLAUDE_CONFIG_DIR" || bad "--skill respeta CLAUDE_CONFIG_DIR"

# --- errores
"$NEW" >/dev/null 2>&1; expect_rc 1 "$?" "sin argumentos: uso"
"$NEW" "$WORK/nope" x >/dev/null 2>&1; expect_rc 1 "$?" "carpeta inexistente"
"$NEW" "$R" 'Mal Slug' >/dev/null 2>&1; expect_rc 1 "$?" "slug inválido"
"$NEW" "$R" x --raro >/dev/null 2>&1; expect_rc 1 "$?" "opción desconocida"
expect_has "$("$NEW" "$R" x --memory 2>&1)" "--global" "--memory explica su reemplazo"
# --- casos hostiles: un archivo tuyo nunca se pierde
R="$WORK/ajeno"; new_repo "$R"; mkdir -p "$R/.claude/skills/spec"; echo mio > "$R/.claude/skills/spec/SKILL.md"
"$NEW" "$R" --upgrade >/dev/null; expect_rc mio "$(cat "$R/.claude/skills/spec/SKILL.md")" "upgrade respeta un archivo tuyo que no está en el manifiesto"
R="$WORK/roto"; mkdir -p "$R/.claude/skills/spec"; echo mio > "$R/.claude/skills/spec/SKILL.md"; echo "gitdir: $WORK/no-existe" > "$R/.git"
(cd "$R" && "$NEW" "$R" --upgrade >/dev/null 2>&1); expect_rc mio "$(cat "$R/.claude/skills/spec/SKILL.md")" "upgrade respeta tus archivos aunque git falle"

R="$WORK/dos"; new_repo "$R"; "$NEW" "$R" dos >/dev/null; echo '# mio' >> "$R/.claude/hooks/session-context.sh"
"$NEW" "$R" --upgrade >/dev/null; grep -q 'session-context.sh' "$R/.claude/.template-manifest"; expect_rc 0 "$?" "el manifiesto recuerda la versión original de lo que modificaste"

R="$WORK/evals-propio"; new_repo "$R"; mkdir "$R/evals"; echo x > "$R/evals/nota"; "$NEW" "$R" --upgrade >/dev/null
[[ ! -e "$R/evals/run.sh" ]] && ok "upgrade no invade un evals/ que no es del template" || bad "upgrade no invade un evals/ que no es del template"

R="$WORK/enlaces"; new_repo "$R"; mkdir -p "$WORK/fuera" "$R/.claude"; ln -s "$WORK/fuera/CLAUDE.md" "$R/CLAUDE.md"; ln -s "$WORK/fuera" "$R/.claude/hooks"
out="$("$NEW" "$R" enlaces)"; expect_rc "" "$(ls -A "$WORK/fuera")" "no escribe fuera del repo a través de enlaces"
expect_has "$out" "fuera" "avisa de los enlaces que salen del repo"

R="$WORK/estorbo"; new_repo "$R"; echo x > "$R/scripts"
out="$("$NEW" "$R" estorbo)"; expect_rc 0 "$?" "un archivo donde va una carpeta no corta la instalación"
expect_rc x "$(cat "$R/scripts")" "conserva ese archivo"
[[ -f "$R/.gitignore" && -f "$R/.claude/.template-manifest" ]] && ok "y termina el resto" || bad "y termina el resto"

R="$WORK/neg"; new_repo "$R"; printf '!.env.test\n' > "$R/.gitignore"; "$NEW" "$R" neg >/dev/null
git -C "$R" check-ignore -q .env.test; expect_rc 1 "$?" "respeta tus excepciones de .gitignore"
R="$WORK/rel"; new_repo "$R"; (cd "$WORK" && "$NEW" "$R" rel --vault-root notas >/dev/null)
expect_has "$(cat "$R/CLAUDE.md")" "$WORK/notas/rel/" "--vault-root relativo se guarda como ruta absoluta"

R="$WORK/ver"; new_repo "$R"; "$NEW" "$R" ver >/dev/null
verify_says() { awk -v c="$1" '/^CHECKS=\($/ { print; print "  \"" c "\""; next } { print }' "$ROOT/project/scripts/verify.sh" > "$R/scripts/verify.sh"; "$R/scripts/verify.sh" >/dev/null 2>&1; echo $?; }
expect_rc 1 "$(verify_says 'exit 3')" "verify: un check que sale con 3 es rojo, no 'sin configurar'"
expect_rc 1 "$(verify_says 'false | cat')" "verify: un fallo dentro de una tubería es rojo"
expect_rc 0 "$(verify_says 'true')" "verify: todo en verde sale con 0"
finish
