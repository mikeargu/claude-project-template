#!/usr/bin/env bash
set -uo pipefail
source "$(dirname "$0")/lib.sh"
HOOK="$ROOT/project/.claude/hooks/verify-on-stop.sh"
R="$WORK/repo"; new_repo "$R"
mkdir -p "$R/scripts"
echo 'v1' > "$R/app.js"; echo '# doc' > "$R/README.md"

verify_with() { printf '#!/usr/bin/env bash\necho run >> "%s/runs"\n%s\n' "$WORK" "$1" > "$R/scripts/verify.sh"; chmod +x "$R/scripts/verify.sh"; }
runs() { if [[ -f "$WORK/runs" ]]; then wc -l < "$WORK/runs" | tr -d ' '; else echo 0; fi; }
baseline() { printf '{"session_id":"s1","source":"%s"}' "${1:-startup}" | CLAUDE_PROJECT_DIR="$R" "$HOOK" --baseline; }
stop() { printf '{"session_id":"%s","stop_hook_active":%s}' "${2:-s1}" "${1:-false}" | CLAUDE_PROJECT_DIR="$R" "$HOOK" 2>"$WORK/err"; }

verify_with 'exit 0'
git -C "$R" add -A; git -C "$R" commit -qm init

baseline; stop >/dev/null; expect_rc 0 "$?" "sin cambios: deja terminar"
expect_rc 0 "$(runs)" "sin cambios: no corre verify"

echo 'nota' >> "$R/README.md"; stop >/dev/null
expect_rc 0 "$(runs)" "solo Markdown: no corre verify"
echo finder > "$R/.DS_Store"; stop >/dev/null; expect_rc 0 "$(runs)" ".DS_Store de Finder: no corre verify"

echo 'v2' > "$R/app.js"; stop >/dev/null; expect_rc 0 "$?" "verde: deja terminar"
expect_rc 1 "$(runs)" "código cambiado: corre verify una vez"
stop >/dev/null; expect_rc 1 "$(runs)" "mismo código ya verde: no repite"

git -C "$R" commit -qam cambio; stop >/dev/null
expect_rc 1 "$(runs)" "hacer commit de lo ya verificado no repite"

verify_with 'echo "error TS2345 en app.js"; exit 1'
stop >/dev/null; rc=$?; expect_rc 2 "$rc" "rojo: bloquea el cierre"
expect_has "$(cat "$WORK/err")" "TS2345" "rojo: Claude recibe la salida del fallo"

out="$(stop true)"; expect_rc 0 "$?" "segundo intento rojo: no entra en bucle"
expect_has "$(jq -r .systemMessage <<<"$out")" "falla" "segundo intento rojo: avisa a la persona"

verify_with 'exit 3'; stop >/dev/null; expect_rc 0 "$?" "verify sin configurar: no molesta"

echo nuevo > "$R/nuevo.js"; verify_with 'exit 1'; stop >/dev/null
expect_rc 2 "$?" "archivo sin seguimiento también cuenta como cambio"

# Árbol sucio ANTES de la sesión: no es culpa de esta sesión.
printf '{"session_id":"s2","source":"startup"}' | CLAUDE_PROJECT_DIR="$R" "$HOOK" --baseline
stop false s2 >/dev/null; expect_rc 0 "$?" "cambios previos a la sesión: no bloquea"

# Compactar a mitad de tarea no debe mover la línea base.
echo v9 > "$R/app.js"
printf '{"session_id":"s2","source":"compact"}' | CLAUDE_PROJECT_DIR="$R" "$HOOK" --baseline
stop false s2 >/dev/null; expect_rc 2 "$?" "tras compactar sigue exigiendo verde"

# Worktree: el hook juzga el worktree donde se trabaja, no el repo original.
verify_with 'exit 0'; git -C "$R" add -A; git -C "$R" commit -qm wt
git -C "$R" worktree add -q "$WORK/wt"
in_wt() { printf '{"session_id":"s3","source":"startup","cwd":"%s"}' "$WORK/wt" | CLAUDE_PROJECT_DIR="$R" "$HOOK" "$@" 2>/dev/null; }
in_wt --baseline; in_wt; expect_rc 0 "$?" "worktree sin cambios: deja terminar"
printf '#!/usr/bin/env bash\nexit 1\n' > "$WORK/wt/scripts/verify.sh"
in_wt; expect_rc 2 "$?" "worktree con cambios rojos: bloquea"

expect_rc "" "$(git -C "$R" diff --cached --name-only)" "no toca el índice del usuario"
rm "$R/scripts/verify.sh"; stop >/dev/null; expect_rc 0 "$?" "sin verify.sh: no hace nada"
mkdir "$WORK/nogit"; printf '{}' | CLAUDE_PROJECT_DIR="$WORK/nogit" "$HOOK"; expect_rc 0 "$?" "fuera de git: no hace nada"
# El repo del usuario queda idéntico: índice, objetos y árbol, también con split index.
R="$WORK/intacto"; new_repo "$R"; mkdir "$R/scripts"; echo a > "$R/a.js"; echo b > "$R/b.js"; verify_with 'exit 0'
git -C "$R" add -A; git -C "$R" commit -qm init; git -C "$R" config core.splitIndex true; git -C "$R" config splitIndex.maxPercentChange 0
echo a2 > "$R/a.js"; git -C "$R" add a.js; echo b2 > "$R/b.js"; echo c > "$R/c.js"
state() { git -C "$R" diff --cached; git -C "$R" status --porcelain; find "$R/.git/objects" -type f | sort; find "$R/.git" -maxdepth 1 -name '*index*' | sort; }
before="$(state)"; baseline; echo d > "$R/d.js"; stop >/dev/null; rm "$R/d.js"
expect_rc "$before" "$(state)" "no altera índice, objetos ni árbol del usuario"

# Reanudar una sesión no perdona lo que quedó en rojo.
verify_with 'exit 1'; baseline startup; echo v2 > "$R/a.js"; baseline resume; stop >/dev/null; expect_rc 2 "$?" "tras reanudar sigue exigiendo verde"

# Un repo anidado sin commits no desactiva el hook.
mkdir "$R/vendor"; git -C "$R/vendor" init -q; echo x > "$R/vendor/x"; echo v3 > "$R/a.js"
stop >/dev/null; expect_rc 2 "$?" "un repo anidado sin commits no desactiva el hook"

# Monorepo: manda el verify.sh del paquete donde está la configuración.
R="$WORK/mono"; new_repo "$R"; mkdir -p "$R/scripts" "$R/pkg/scripts"; verify_with 'exit 0'
printf '#!/usr/bin/env bash\nexit 1\n' > "$R/pkg/scripts/verify.sh"; chmod +x "$R/pkg/scripts/verify.sh"; echo x > "$R/pkg/a.js"
jq -n --arg c "$R/pkg" '{session_id:"m",cwd:$c}' | CLAUDE_PROJECT_DIR="$R/pkg" "$HOOK" 2>/dev/null; expect_rc 2 "$?" "monorepo: usa el verify.sh del paquete"

# Sin jq no puede saber si ya insistió: avisa y no bloquea.
mkdir "$WORK/bin"; for t in bash git awk cat dirname tr; do ln -s "$(command -v "$t")" "$WORK/bin/$t"; done
printf '{"stop_hook_active":true}' | PATH="$WORK/bin" CLAUDE_PROJECT_DIR="$R/pkg" "$HOOK" 2>/dev/null; expect_rc 1 "$?" "sin jq: avisa y no bloquea"
finish
