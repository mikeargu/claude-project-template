#!/usr/bin/env bash
# Dice dónde está la plantilla y qué toca hacer en la carpeta actual. No escribe nada.
set -euo pipefail

# -P sigue el enlace de ~/.claude/skills hasta la carpeta real de la plantilla.
template="$(cd -P "$(dirname "${BASH_SOURCE[0]}")" && cd ../.. && pwd)"
project="$(pwd -P)"
home="$(cd -P "$HOME" && pwd)"
claude_home="$(cd -P "${CLAUDE_CONFIG_DIR:-$HOME/.claude}" 2>/dev/null && pwd || echo "$HOME/.claude")"
root="$(git rev-parse --show-toplevel 2>/dev/null || true)"

has_config() {
  local f
  for f in CLAUDE.md CLAUDE.local.md AGENTS.md GEMINI.md .cursorrules .cursor/rules .windsurfrules \
    .github/copilot-instructions.md .claude/{CLAUDE.md,settings.json,rules,commands,agents,skills}; do
    [[ ! -e "$f" ]] || return 0
  done
  return 1
}

# Lo que GitHub crea al abrir un repo no cuenta como proyecto empezado.
is_empty() {
  [[ -z "$(find . -mindepth 1 -maxdepth 1 ! -name .git ! -name .gitignore ! -name .gitattributes \
    ! -name .DS_Store ! -name .claude ! -iname 'README*' ! -iname 'LICENSE*' -print)" ]]
}

is_not_a_project() {
  [[ "$project" == / || "$project" == "$home" || ! -r . ||
    "$project/" == "$template/"* || "$project/" == "$claude_home/"* ]]
}

mode() {
  if is_not_a_project; then echo detener
  elif [[ -f .claude/.template-manifest ]]; then echo actualizar
  elif has_config; then echo migrar
  elif is_empty; then echo empezar
  else echo configurar
  fi
}

echo "modo: $(mode)"
echo "plantilla: $template"
echo "proyecto: $project"
if [[ -n "$root" ]]; then echo "git: sí"; else echo "git: no"; fi
if [[ -n "$root" && ! "$root" -ef "$project" ]]; then echo "raíz del repo: $root"; fi
