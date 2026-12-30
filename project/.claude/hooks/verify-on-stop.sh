#!/usr/bin/env bash
# Stop: si el código cambió en esta sesión, corre scripts/verify.sh antes de dejar
# que Claude termine. Si falla, le devuelve el error para que lo arregle.
#
# - Una sola insistencia por turno; si sigue rojo, avisa a la persona y suelta.
# - No repite sobre un código que ya juzgó, ni por cambios solo de Markdown o .DS_Store.
# - No reclama cambios que ya estaban antes de la sesión (--baseline, SessionStart).
# - scripts/verify.sh con exit 3 = "sin configurar": no hace nada.
set -uo pipefail

MAX_LINES=60
MAX_CHARS=6000
KEEP_DAYS=14
NOT_CONFIGURED=3

# Sin jq no puede saber si ya insistió en este turno: avisa (exit 1 no bloquea) y suelta.
command -v jq >/dev/null 2>&1 || { echo "verify-on-stop: falta 'jq'; no se verificó el cambio." >&2; exit 1; }
input="$(cat)"
field() { jq -r --arg k "$1" '.[$k] // empty' <<<"$input" 2>/dev/null; }
common_dir() { git -C "$1" rev-parse --path-format=absolute --git-common-dir 2>/dev/null; }

# En un worktree, cwd apunta a él y CLAUDE_PROJECT_DIR puede apuntar al repo original.
project="${CLAUDE_PROJECT_DIR:-$PWD}"
cwd="$(field cwd)"
if [[ -n "$cwd" && -n "$(common_dir "$cwd")" && "$(common_dir "$cwd")" == "$(common_dir "$project")" ]]; then
  top="$(git -C "$cwd" rev-parse --show-toplevel)"
  prefix="$(git -C "$project" rev-parse --show-prefix)"   # paquete de un monorepo
  [[ -x "$top/${prefix}scripts/verify.sh" ]] && project="$top/${prefix%/}"
fi

verify="$project/scripts/verify.sh"
[[ -x "$verify" ]] || exit 0
git_dir="$(git -C "$project" rev-parse --absolute-git-dir 2>/dev/null)" || exit 0

# Huella del contenido (con seguimiento o no), sin tocar el índice ni los objetos del repo.
fingerprint() (
  tmp="$(mktemp -d)" || exit 1
  trap 'rm -rf "$tmp"' EXIT
  cd "$(git -C "$project" rev-parse --show-toplevel)" || exit 1
  # -p conserva la fecha: git la usa para detectar ediciones hechas en el mismo segundo.
  [[ ! -f "$git_dir/index" ]] || cp -p "$git_dir/index" "$tmp/index"
  GIT_ALTERNATE_OBJECT_DIRECTORIES="$(git rev-parse --path-format=absolute --git-path objects)"
  export GIT_ALTERNATE_OBJECT_DIRECTORIES GIT_INDEX_FILE="$tmp/index" GIT_OBJECT_DIRECTORY="$tmp/objects"
  mkdir -p "$tmp/objects"
  # splitIndex escribiría en el .git real. --ignore-errors: un repo anidado sin commits
  # hace fallar a add, pero el resto sí queda registrado.
  git -c core.splitIndex=false add -A --ignore-errors >/dev/null 2>&1 || true
  git -c core.splitIndex=false rm -rq --cached --ignore-unmatch -- '*.md' '*.DS_Store' >/dev/null 2>&1 || exit 1
  git -c core.splitIndex=false write-tree
)

session="$(field session_id | tr -cd 'A-Za-z0-9_-')"
state_dir="$git_dir/claude-verify"
state="$state_dir/${session:-default}"
remember() { mkdir -p "$state_dir" && printf '%s\n' "$1" > "$state"; }

if [[ "${1:-}" == "--baseline" ]]; then
  source="$(field source)"
  # Compactar ocurre a mitad de la tarea: mover la línea base escondería cambios.
  [[ "$source" != "compact" ]] || exit 0
  [[ "$source" != "resume" || ! -f "$state" ]] || exit 0
  [[ ! -d "$state_dir" ]] || find "$state_dir" -type f -mtime +"$KEEP_DAYS" -delete
  current="$(fingerprint)" && remember "$current"
  exit 0
fi

current="$(fingerprint)" || exit 0
[[ ! -f "$state" || "$(cat "$state")" != "$current" ]] || exit 0

output="$(cd "$project" && "$verify" 2>&1 </dev/null)"
status=$?
[[ $status -ne $NOT_CONFIGURED ]] || exit 0
if [[ $status -eq 0 ]]; then
  remember "$current"
  exit 0
fi

if [[ "$(field stop_hook_active)" == "true" ]]; then
  remember "$current"
  jq -n --arg m "scripts/verify.sh sigue fallando (exit $status). Claude terminó con el código en rojo." '{systemMessage: $m}'
  exit 0
fi

{
  echo "scripts/verify.sh falló (exit $status) y el código cambió en esta sesión."
  echo "Arregla la causa. Si el fallo no viene de tus cambios o necesita una decisión de la persona, explícalo en vez de esquivarlo."
  echo "--- salida (final) ---"
  tail -n "$MAX_LINES" <<<"$output" | tail -c "$MAX_CHARS"
} >&2
exit 2
