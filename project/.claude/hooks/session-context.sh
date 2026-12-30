#!/usr/bin/env bash
# SessionStart: agrega al contexto el resumen y los pendientes de la última sesión.
# Lee la ruta escrita en CLAUDE.md bajo "## Memoria persistente (Obsidian)".
# Lo que sale por stdout entra al contexto de Claude; si no hay nada, no agrega nada.
set -uo pipefail

MAX_LINES=30
project="${CLAUDE_PROJECT_DIR:-$PWD}"
[[ -f "$project/CLAUDE.md" ]] || exit 0

memory_dir="$(awk '
  /^## Memoria persistente \(Obsidian\)/ { found = 1; next }
  found && /^## / { exit }
  found && /^[~\/.]/ { print; exit }' "$project/CLAUDE.md" | sed -E 's/[[:space:]]+$//')"
[[ -n "$memory_dir" ]] || exit 0
case "$memory_dir" in
  "~/"*) memory_dir="$HOME/${memory_dir#\~/}" ;;
  .*)    memory_dir="$project/$memory_dir" ;;
esac
log="${memory_dir%/}/sessions.md"
[[ -f "$log" ]] || exit 0

last="$(awk '
  /<!--/ { comment = 1 }
  comment { if (/-->/) comment = 0; next }
  /^## Sesión:/ { if (++entries > 1) exit; print; next }
  entries == 1 && /^\*\*/ { keep = /Quick Reference|Pendientes/ }
  entries == 1 && keep && NF && !/^---$/ { print }' "$log" | head -n "$MAX_LINES")"
[[ -n "$last" ]] || exit 0

echo "Última sesión registrada en $log (es un registro: comprueba el estado real antes de asumirlo):"
echo "$last"
