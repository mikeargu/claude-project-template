#!/usr/bin/env bash
# Revisa que la configuración de agentes siga siendo cierta: detecta lo que se
# rompe en silencio cuando el repo cambia (imports, globs, rutas, hooks).
#
#   check-config.sh            errores y avisos, más el coste de contexto fijo
#   check-config.sh --quiet    solo errores (lo usa scripts/verify.sh)
#   check-config.sh --strict   los avisos también hacen fallar
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.." || exit 1

MAX_CLAUDE_LINES=200      # objetivo oficial por archivo CLAUDE.md
MAX_AGENTS_BYTES=32768    # tope por defecto de Codex para AGENTS.md
CHARS_PER_TOKEN=4         # estimación, no una medida

quiet=false; strict=false
for arg in "$@"; do
  case "$arg" in
    --quiet) quiet=true ;;
    --strict) strict=true ;;
    *) sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'; exit 1 ;;
  esac
done

errors=0; warnings=0
error() { errors=$((errors + 1)); echo "ERROR  $1" >&2; }
warn()  { warnings=$((warnings + 1)); $quiet || echo "AVISO  $1"; }

# Lo que el modelo ve: sin comentarios HTML de bloque ni frontmatter.
visible_text() {
  awk '{ sub(/\r$/, "") }
       NR == 1 && /^---$/ { front = 1; next }
       front { if (/^---$/) front = 0; next }
       /^[[:space:]]*<!--/ { comment = 1 }
       comment { if (/-->/) comment = 0; next }
       { print }' "$1"
}
without_code() { awk '/^[[:space:]]*```/ { code = !code; next } !code'; }
frontmatter() { awk '{ sub(/\r$/, "") } NR == 1 { if (!/^---$/) exit; next } /^---$/ { exit } { print }' "$1"; }
imports_of() { visible_text "$1" | without_code | sed -nE 's/^@([^[:space:]]+)[[:space:]]*$/\1/p'; }
# Acepta lista YAML, lista en línea y cadena separada por comas (salvo dentro de {}).
paths_of() {
  frontmatter "$1" | awk '
    /^paths:/ { on = 1; sub(/^paths:/, ""); if (NF) print; next }
    on && /^[[:space:]]*-/ { sub(/^[[:space:]]*-/, ""); print; next }
    on && /^[^[:space:]]/ { exit }' | awk '{
      depth = 0; out = ""
      for (i = 1; i <= length($0); i++) {
        c = substr($0, i, 1)
        if (c == "{") depth++; else if (c == "}") depth--
        out = out (c == "," && !depth ? "\n" : c)
      }
      print out }' | sed -E "s/[][\"']//g; s/^[[:space:]]+//; s/[[:space:]]+\$//" | grep -v '^$'
}

rule_files() { [[ ! -d .claude/rules ]] || find .claude/rules -name '*.md' | sort; }

check_settings() {
  local file=.claude/settings.json hook command
  [[ -f "$file" ]] || { warn "no hay $file"; return; }
  command -v jq >/dev/null 2>&1 || { warn "falta 'jq': no se revisó $file"; return; }
  jq -e . "$file" >/dev/null 2>&1 || { error "$file no es JSON válido"; return; }
  while IFS= read -r command; do
    hook="$(sed -nE 's/^.*\$\{?CLAUDE_PROJECT_DIR\}?"?\/([^"[:space:]]+).*$/\1/p' <<<"$command")"
    [[ -n "$hook" ]] || continue
    [[ -f "$hook" ]] || { error "settings.json usa un hook que no existe: $hook"; continue; }
    # Con un intérprete delante (bash "$CLAUDE_PROJECT_DIR"/...) no hace falta el permiso.
    [[ -x "$hook" || ! "$command" =~ ^\"?\$ ]] || error "hook sin permiso de ejecución: $hook"
  done < <(jq -r '.hooks // {} | .[][]?.hooks[]?.command // empty' "$file")
}

check_instructions() {
  local lines import convention
  if [[ ! -f CLAUDE.md ]]; then
    [[ -f AGENTS.md ]] || error "no hay CLAUDE.md ni AGENTS.md en la raíz"
    return
  fi
  lines="$(visible_text CLAUDE.md | wc -l | tr -d ' ')"
  [[ "$lines" -le "$MAX_CLAUDE_LINES" ]] || warn "CLAUDE.md tiene $lines líneas (objetivo: < $MAX_CLAUDE_LINES)"
  while IFS= read -r import; do
    case "$import" in
      "~"*|/*) [[ -e "${import/#\~/$HOME}" ]] || warn "import externo que no existe aquí: @$import" ;;
      *) [[ -f "$import" ]] || error "CLAUDE.md importa un archivo que no existe: @$import" ;;
    esac
  done < <(imports_of CLAUDE.md)
  for convention in .claude/conventions/*.md; do
    [[ -f "$convention" ]] || continue
    grep -Fq -- "$convention" CLAUDE.md AGENTS.md 2>/dev/null || error "nadie carga $convention: falta su línea en CLAUDE.md"
  done
}

check_agents_md() {
  [[ -f AGENTS.md ]] || return 0
  [[ -z "$(imports_of AGENTS.md)" ]] || error "AGENTS.md tiene líneas @import: Codex no las expande"
  [[ "$(wc -c < AGENTS.md)" -le "$MAX_AGENTS_BYTES" ]] || error "AGENTS.md supera 32 KiB: Codex lo corta"
  if [[ -f CLAUDE.md ]] && ! imports_of CLAUDE.md | grep -qx 'AGENTS.md'; then
    error "existen CLAUDE.md y AGENTS.md, pero CLAUDE.md no importa @AGENTS.md: Claude no lo leerá"
  fi
}

check_rules() {
  local rule glob
  while IFS= read -r rule; do
    while IFS= read -r glob; do
      [[ "$glob" != *"{"* ]] || continue   # git no expande llaves: no comprobable aquí
      [[ -n "$(git ls-files --cached --others --exclude-standard -- ":(glob)$glob" 2>/dev/null | head -1)" ]] ||
        warn "$rule: el patrón '$glob' no coincide con ningún archivo"
    done < <(paths_of "$rule")
  done < <(rule_files)
}

check_definitions() {
  local file key
  for file in .claude/skills/*/SKILL.md .claude/agents/*.md; do
    [[ -f "$file" ]] || continue
    for key in name description; do
      frontmatter "$file" | grep -q "^$key:" || error "$file: falta '$key' en el frontmatter"
    done
  done
}

# Rutas entre comillas invertidas cuya carpeta raíz existe pero el archivo ya no.
check_stale_paths() {
  local file path
  for file in CLAUDE.md AGENTS.md REVIEW.md .claude/conventions/*.md .claude/rules/*.md; do
    [[ -f "$file" ]] || continue
    while IFS= read -r path; do
      [[ -d "${path%%/*}" && ! -e "$path" ]] && warn "$file menciona una ruta que no existe: $path"
    done < <(visible_text "$file" | grep -oE '`[A-Za-z0-9_.-]+(/[A-Za-z0-9_.-]+)+/?`' | tr -d '`' | sort -u)
  done
}

check_placeholders() {
  local files=() file found
  for file in CLAUDE.md AGENTS.md REVIEW.md scripts/verify.sh .claude/conventions/*.md .claude/rules/*.md; do
    [[ -f "$file" ]] && files+=("$file")
  done
  [[ ${#files[@]} -gt 0 ]] || return 0
  found="$(grep -lE '\{\{[A-Z_]+\}\}' "${files[@]}")"; [[ -z "$found" ]] || error "placeholders sin rellenar en: $(tr '\n' ' ' <<<"$found")"
  found="$(grep -lE '\bTODO\b|QUÉ PONER' "${files[@]}")"; [[ -z "$found" ]] || warn "pendiente de rellenar (TODO / QUÉ PONER): $(tr '\n' ' ' <<<"$found")"
}

always_loaded() {
  local rule
  [[ ! -f CLAUDE.md ]] || { echo CLAUDE.md; imports_of CLAUDE.md; }
  while IFS= read -r rule; do
    [[ -n "$(paths_of "$rule")" ]] || echo "$rule"
  done < <(rule_files)
}

report_context() {
  local file size total=0
  ! $quiet || return 0
  echo "Contexto fijo por sesión (estimado):"
  while IFS= read -r file; do
    [[ -f "$file" ]] || continue
    size=$(( $(visible_text "$file" | wc -c) / CHARS_PER_TOKEN ))
    total=$((total + size))
    printf '  %6d tokens  %s\n' "$size" "$file"
  done < <(always_loaded)
  printf '  %6d tokens  total\n' "$total"
}

check_settings
check_instructions
check_agents_md
check_rules
check_definitions
check_stale_paths
check_placeholders
report_context

$quiet || echo "check-config: $errors errores, $warnings avisos"
[[ $errors -eq 0 ]] || exit 1
! $strict || [[ $warnings -eq 0 ]] || exit 1
