#!/usr/bin/env bash
# Copia el template de Claude Code a un repo nuevo.
#
#   new-project.sh <repo-dir> <slug> [--vault] [--memory] [--dry-run]
#
#   <repo-dir>  carpeta del proyecto (debe existir)
#   <slug>      nombre corto en minúsculas para el vault (p. ej. acme-notes)
#   --vault     crea ~/Documents/Obsidian Vault/Areas/Work/Projects/<slug>/
#   --memory    siembra ~/.claude/projects/<path-slug>/memory/ con memory-seeds/
#   --dry-run   solo muestra lo que haría
#
# Nunca sobrescribe: si un archivo ya existe en el destino, lo salta y lo lista.

set -euo pipefail

TEMPLATE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VAULT_ROOT="$HOME/Documents/Obsidian Vault/Areas/Work/Projects"
CLAUDE_PROJECTS="$HOME/.claude/projects"

usage() {
  sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//'
  exit 1
}

[[ $# -lt 2 ]] && usage

REPO_DIR="$1"
SLUG="$2"
shift 2

WITH_VAULT=false
WITH_MEMORY=false
DRY_RUN=false
for arg in "$@"; do
  case "$arg" in
    --vault)   WITH_VAULT=true ;;
    --memory)  WITH_MEMORY=true ;;
    --dry-run) DRY_RUN=true ;;
    *) echo "Opción desconocida: $arg" >&2; usage ;;
  esac
done

if [[ ! -d "$REPO_DIR" ]]; then
  echo "No existe el directorio: $REPO_DIR" >&2
  exit 1
fi
if [[ ! "$SLUG" =~ ^[a-z0-9][a-z0-9-]*$ ]]; then
  echo "Slug inválido '$SLUG': solo minúsculas, números y guiones." >&2
  exit 1
fi

REPO_DIR="$(cd "$REPO_DIR" && pwd)"
PROJECT="$(basename "$REPO_DIR")"
if [[ ! "$PROJECT" =~ ^[A-Za-z0-9._\ -]+$ ]]; then
  echo "Nombre de carpeta con caracteres no soportados: $PROJECT" >&2
  exit 1
fi
TODAY="$(date +%Y-%m-%d)"
# Claude Code nombra la carpeta de memoria con la ruta absoluta, cambiando todo lo
# no alfanumérico por '-' (/Users/me/Developer/acme-notes → -Users-me-Developer-acme-notes).
PATH_SLUG="$(printf '%s' "$REPO_DIR" | sed 's/[^A-Za-z0-9]/-/g')"

copied=()
skipped=()

# copy_tree <src-dir> <dst-dir>: copia recursiva rellenando placeholders, sin sobrescribir.
copy_tree() {
  local src_root="$1" dst_root="$2" rel src dst
  while IFS= read -r -d '' src; do
    rel="${src#"$src_root"/}"
    dst="$dst_root/$rel"
    if [[ -e "$dst" ]]; then
      skipped+=("$dst")
      continue
    fi
    copied+=("$dst")
    $DRY_RUN && continue
    mkdir -p "$(dirname "$dst")"
    sed -e "s|{{PROJECT}}|$PROJECT|g" \
        -e "s|{{SLUG}}|$SLUG|g" \
        -e "s|{{DATE}}|$TODAY|g" \
        "$src" > "$dst"
    if [[ -x "$src" ]]; then chmod +x "$dst"; fi
  done < <(find "$src_root" -type f ! -name '.DS_Store' -print0)
}

copy_tree "$TEMPLATE_DIR/project" "$REPO_DIR"

if $WITH_VAULT; then
  copy_tree "$TEMPLATE_DIR/obsidian" "$VAULT_ROOT/$SLUG"
fi

if $WITH_MEMORY; then
  copy_tree "$TEMPLATE_DIR/memory-seeds" "$CLAUDE_PROJECTS/$PATH_SLUG/memory"
fi

$DRY_RUN && echo "[dry-run] nada se escribió."
echo "Proyecto: $PROJECT   slug: $SLUG   memoria: $CLAUDE_PROJECTS/$PATH_SLUG/memory"
echo
echo "Creados (${#copied[@]}):"
for f in "${copied[@]+"${copied[@]}"}"; do echo "  + $f"; done
if [[ ${#skipped[@]} -gt 0 ]]; then
  echo
  echo "Ya existían, no se tocaron (${#skipped[@]}):"
  for f in "${skipped[@]}"; do echo "  = $f"; done
fi

cat <<EOF

Siguientes pasos:
  1. Rellena los TODO de CLAUDE.md y .claude/conventions/*.md (borra lo que no aplique).
  2. cat "$REPO_DIR/gitignore.snippet" >> "$REPO_DIR/.gitignore" && rm "$REPO_DIR/gitignore.snippet"
  3. ¿Sin Codex? rm "$REPO_DIR/AGENTS.md"
  4. Abre Claude en el repo y corre /resume.
EOF
