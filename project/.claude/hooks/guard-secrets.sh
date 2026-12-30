#!/usr/bin/env bash
# PreToolUse(Bash): impide que un comando imprima, copie o suba archivos de secretos.
#
# Los `deny` de settings.json ya cubren Read/Edit y los comandos que Claude Code
# reconoce (cat, head...). Este hook cubre lo que se les escapa: `< .env`,
# `python -c`, `find -exec`, `git add`, `env`, claves privadas.
# Es una red contra accidentes, no una frontera de seguridad: un script propio
# puede leer el archivo. Para una frontera real, activa el sandbox (docs/reference.md §5 de la plantilla).
#
# exit 2 = bloquear (stderr le llega a Claude); exit 0 = dejar pasar.
# Las reglas están en lib/secret-rules.sh.
set -uo pipefail
# Un fallo del propio guard también bloquea: cualquier salida que no sea 0 pasa a 2.
status=0
trap 'status=$?; [[ $status -eq 0 ]] || exit 2' EXIT

block() {
  echo "Bloqueado por guard-secrets: $1" >&2
  echo "Para ver qué variables hay sin exponer valores: .claude/scripts/env-names.sh <archivo>" >&2
  exit 2
}

LIB="$(dirname "${BASH_SOURCE[0]}")/lib"
MAX_DEPTH=5
command -v jq >/dev/null 2>&1 || block "falta 'jq', no puedo revisar el comando (instálalo: brew/apt install jq)."
[[ -r "$LIB/shell-words.awk" && -r "$LIB/secret-rules.sh" ]] || block "faltan archivos en .claude/hooks/lib/."
# shellcheck source=project/.claude/hooks/lib/secret-rules.sh
source "$LIB/secret-rules.sh"

input="$(cat)"
cmd="$(jq -er '.tool_input.command // ""' 2>/dev/null <<<"$input")" || block "no pude leer la entrada del hook."
[[ -n "$cmd" ]] || exit 0
CWD="$(jq -r '.cwd // empty' <<<"$input")"
CWD="${CWD:-$PWD}"

# Quita lo que va antes del comando (sudo, env X=1, then...) y deja el resto en REST.
unwrap() {
  local name
  while [[ $# -gt 0 ]]; do
    if [[ "$1" =~ ^([A-Za-z_][A-Za-z0-9_]*)\+?=(.*)$ ]]; then
      name="${BASH_REMATCH[1]}"
      ! is_secret "${BASH_REMATCH[2]}" || TAINTED+=" $name"
      shift; continue
    fi
    case "${1##*/}" in
      then|do|else|elif|if|while|until|!|time|nohup|command|exec|builtin) shift ;;
      timeout|nice|sudo|doas)
        shift
        while [[ "${1:-}" == -* || "${1:-}" =~ ^[0-9.]+[smhd]?$ ]]; do case "$1" in -u|-g|-n|-k|-s) shift ;; esac; [[ $# -eq 0 ]] || shift; done ;;
      env)
        shift
        while [[ "${1:-}" == -* ]]; do case "$1" in -u|-C) shift ;; esac; [[ $# -eq 0 ]] || shift; done
        while [[ "${1:-}" =~ ^[A-Za-z_][A-Za-z0-9_]*= ]]; do shift; done
        [[ $# -gt 0 ]] || block "'env' imprime todas las variables de entorno." ;;
      xargs)
        shift
        while [[ "${1:-}" == -* ]]; do
          case "$1" in
            -a|--arg-file) ! is_secret "${2:-}" || block "xargs lee un archivo de secretos."; shift ;;
            -I|-n|-P|-L|-d|-s|-E) shift ;;
          esac
          [[ $# -eq 0 ]] || shift
        done
        ! $LISTED || ! is_reader "${1:-}" || block "xargs pasa archivos de secretos a ${1:-}." ;;
      *) break ;;
    esac
  done
  REST=("$@")
}

check_simple() { # un comando simple, ya separado en palabras
  local word words=() cmd
  HEREDOC_FOR=""
  for word in "$@"; do
    case "$word" in
      $'\002'*) ! is_secret "${word:1}" || block "la redirección lee un archivo de secretos." ;;
      $'\005') HEREDOC_FOR=pending ;;
      *) words+=("$word") ;;
    esac
  done
  unwrap ${words[@]+"${words[@]}"}
  [[ ${#REST[@]} -gt 0 ]] || return 0
  set -- "${REST[@]}"
  cmd="${1##*/}"; shift
  [[ -z "$HEREDOC_FOR" ]] || HEREDOC_FOR="$cmd"

  case "$cmd" in
    env-names.sh) ;;
    for) [[ $# -lt 2 ]] || ! any_secret "${@:2}" || TAINTED+=" $1" ;;
    printenv) has '^[^-]' "$@" || block "'printenv' imprime todas las variables de entorno." ;;
    set) [[ $# -gt 0 ]] || block "'set' imprime todas las variables." ;;
    export|declare|typeset) has '^-[^px]|^[^-]' "$@" || block "'$cmd' imprime todas las variables de entorno." ;;
    bash|sh|zsh|dash|ksh|ssh|eval|watch) check_nested "$cmd" "$@" ;;
    python*|node|ruby|perl|php|bun|deno) check_interpreter "$cmd" "$@" ;;
    git) check_git "$@" ;;
    grep|egrep|fgrep|rg) check_grep "$cmd" "$@" ;;
    find) check_find "$@" ;;
    ls|echo|printf|fd) ! any_secret "$@" || LISTED=true ;;
    docker|podman|kubectl|docker-compose) [[ $# -eq 0 ]] || CONTAINER_CMD="$cmd" check_container "$@" ;;
    cp|mv|ln) check_copy "$@" ;;
    jq|yq|sed|awk|gawk|mawk) check_filter "$cmd" "$@" ;;
    gh) [[ "${1:-}" != gist && "${1:-}" != release ]] || ! any_secret "$@" || block "gh subiría un archivo de secretos." ;;
    openssl) [[ ! "${1:-}" =~ ^(enc|base64|aes.*)$ ]] && ! has '^-text$' "$@" || [[ "${1:-}" =~ ^(x509|req)$ ]] ||
      ! any_secret "$@" || block "openssl muestra un archivo de secretos." ;;
    *)
      is_reader "$cmd" || return 0
      case "$cmd" in
        scp|rsync) parse "$KEY_OPTIONS|-i|-e|-F|-P" "$@" ;;
        *) parse "$KEY_OPTIONS" "$@" ;;
      esac
      for word in ${OPTS[@]+"${OPTS[@]}"} ${POS[@]+"${POS[@]}"}; do
        [[ "$word" == of=* ]] || ! is_secret "$word" || block "$cmd lee un archivo de secretos."
      done ;;
  esac
}

DEPTH=0
check_command() { # texto de un comando completo
  local lines line words
  [[ $DEPTH -lt $MAX_DEPTH ]] || block "demasiados comandos anidados para revisarlos."
  DEPTH=$((DEPTH + 1))
  lines="$(printf '%s\n' "$1" | tr -d '\001-\006\037\177' | awk -f "$LIB/shell-words.awk")" || block "no pude analizar el comando."
  while IFS= read -r line; do
    if [[ "$line" == $'\004'* ]]; then
      case "$HEREDOC_FOR" in
        bash|sh|zsh|dash|ksh|ssh) check_command "${line:1}" ;;
        python*|node|ruby|perl|php|bun|deno) check_code "${line:1}" ;;
      esac
    elif [[ -n "$line" ]]; then
      IFS=$'\037' read -r -a words <<<"$line"
      check_simple ${words[@]+"${words[@]}"}
    fi
  done <<<"$lines"
  DEPTH=$((DEPTH - 1))
}

check_command "$cmd"
exit 0
