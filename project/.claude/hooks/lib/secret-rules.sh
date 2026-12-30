# Qué cuenta como archivo de secretos y qué comandos lo exponen.
# Lo carga guard-secrets.sh, que define block() y CWD.
# shellcheck shell=bash
# shellcheck disable=SC2034  # variables que usa guard-secrets.sh

SAFE_NAME='\.env([._-][a-z0-9_-]+)*\.(example|sample|template|dist|ts|js|mjs|md)([^a-z0-9_-]|$)'
ENV_NAME='(^|[^a-z0-9_.-])\.env(rc)?([._-][a-z0-9_-]+)*\.?([^a-z0-9_.-]|$)'
KEY_NAME='[a-z0-9_*-]+\.(pem|key|p12|pfx)([^a-z0-9_.-]|$)|(^|[^a-z0-9_-])id_(rsa|ed25519|ecdsa)(_[a-z0-9_]+)?([^a-z0-9_.-]|$)|\.aws/credentials|(^|/)\.netrc'
READERS=' cat bat head tail less more nl tac cut sort uniq strings xxd od hexdump base64 base32 diff sdiff colordiff comm paste pr fold column rev expand fmt iconv dd vi vim nvim ex ed curl wget http pbcopy xclip scp rsync tar zip gzip aws gsutil gcloud rclone grep egrep fgrep rg jq yq sed awk gawk mawk '
# Opciones cuyo valor nombra un archivo que el comando usa pero no muestra.
KEY_OPTIONS='--cacert|--capath|--cert|--key|--ca-bundle|--exclude|--exclude-from|-E|-x|--output|-o'
QUOTED_FILE="[\"'\`]([^\"'\`]*/)?(\\.env[^\"'\`]*|[^\"'\`/]*\\.(pem|key|p12|pfx))[\"'\`]"
READS_FILE='open|read|values|cat|IO\.|File\.|file_get'
PRINTS_ENV='(print|log|dump|dumps|stringify|dir)\(+ *(dict\()?(os\.environ|process\.env|Deno\.env\.toObject\(\))\)'

TAINTED=""     # variables que guardan el nombre de un archivo de secretos
LISTED=false   # un comando anterior nombró esos archivos (find, ls, echo...)
HEREDOC_FOR="" # comando que recibe el heredoc pendiente

is_secret() { # is_secret <palabra>
  local word="$1" name found=1
  for name in $TAINTED; do
    name='\$\{?'"$name"'([^A-Za-z0-9_]|$)'
    [[ ! "$word" =~ $name ]] || return 0
  done
  shopt -s nocasematch
  while [[ "$word" =~ $SAFE_NAME ]]; do word="${word/"${BASH_REMATCH[0]}"/ }"; done
  if [[ "$word" =~ $ENV_NAME || "$word" =~ $KEY_NAME ]]; then found=0; fi
  shopt -u nocasematch
  return $found
}

any_secret() { local word; for word in "$@"; do ! is_secret "$word" || return 0; done; return 1; }
is_reader() { [[ "$READERS" == *" ${1##*/} "* ]]; }
has() { local want="$1" word; shift; for word in "$@"; do [[ ! "$word" =~ $want ]] || return 0; done; return 1; }

# parse <regex de opciones con valor> <palabras...>: separa OPTS y POS, y descarta
# esas opciones junto con su valor.
parse() {
  local with_value="^($1)\$" assigned="^($1)=" word only_pos=false
  shift; OPTS=() POS=()
  while [[ $# -gt 0 ]]; do
    word="$1"; shift
    if $only_pos || [[ "$word" == - || "$word" != -* ]]; then POS+=("$word")
    elif [[ "$word" == -- ]]; then only_pos=true
    elif [[ "$word" =~ $with_value ]]; then [[ $# -eq 0 ]] || shift
    elif [[ ! "$word" =~ $assigned ]]; then OPTS+=("$word")
    fi
  done
}
opts() { has "$1" ${OPTS[@]+"${OPTS[@]}"}; }
pos_from() { any_secret ${POS[@]+"${POS[@]:$1}"}; }

check_nested() { # bash -c, eval, ssh, docker exec ... sh -c
  local cmd="$1"; shift
  case "$cmd" in
    eval|watch) check_command "$*" ;;
    ssh) parse '-[bcDEeFIiJLlmOopQRSWw]' "$@"; [[ ${#POS[@]} -lt 2 ]] || check_command "${POS[*]:1}" ;;
    *) while [[ $# -gt 1 ]]; do
         if [[ "$1" =~ ^-[a-z]*c$ ]]; then check_command "$2"; return; fi
         shift
       done ;;
  esac
}

check_code() { # código de python, node... en línea o en un heredoc
  local code="$1" match
  [[ ! "$code" =~ $PRINTS_ENV ]] || block "el código imprime todas las variables de entorno."
  [[ "$code" =~ $READS_FILE ]] || return 0
  while [[ "$code" =~ $QUOTED_FILE ]]; do
    match="${BASH_REMATCH[0]}"
    ! is_secret "$match" || block "el código abre un archivo de secretos."
    code="${code/"$match"/ }"
  done
}

check_interpreter() {
  local cmd="$1" inline=false edits=false; shift
  while [[ $# -gt 0 ]]; do
    if [[ "$1" =~ ^-[A-Za-z]*[cepr]$|^--(eval|print)$|^eval$ && $# -gt 1 ]]; then
      inline=true; check_code "$2"; shift
    elif [[ "$1" == -m ]]; then inline=true
    elif [[ "$1" =~ ^-[a-z]*i ]]; then edits=true
    elif $inline && ! $edits && [[ "$cmd" != node ]] && is_secret "$1"; then
      block "$cmd lee un archivo de secretos."
    fi
    shift
  done
}

check_git() {
  while [[ "${1:-}" == -* ]]; do case "$1" in -C|-c|--git-dir|--work-tree) shift ;; esac; shift; done
  local sub="${1:-}" word kept=(); [[ $# -eq 0 ]] || shift
  for word in "$@"; do [[ "$word" =~ ^:(!|\^|\(exclude) ]] || kept+=("$word"); done
  parse '-m|-F|--message|--file|--author|--date|-e' ${kept[@]+"${kept[@]}"}
  case "$sub" in
    add)
      ! pos_from 0 || block "git versionaría un archivo de secretos."
      if opts '^(-[a-zA-Z]*f[a-zA-Z]*|--force)$' && { has '^(\.|\./|\*|:/)$' ${POS[@]+"${POS[@]}"} || opts '^(-[a-zA-Z]*A[a-zA-Z]*|--all)$'; }; then
        block "'git add -f' incluiría archivos ignorados, como .env."
      fi ;;
    commit) ! pos_from 0 || block "git versionaría un archivo de secretos." ;;
    grep) if pos_from 1; then block "git mostraría un archivo de secretos."; fi ;;
    show|diff|blame|annotate|cat-file)
      opts '^--(name-only|name-status|stat)$' || ! pos_from 0 || block "git mostraría un archivo de secretos." ;;
    log|checkout|restore|reset|stash)
      if opts '^(-p|--patch)$' && pos_from 0; then block "git mostraría un archivo de secretos."; fi ;;
    ls-files|status) ! pos_from 0 || LISTED=true ;;
  esac
}

# Un grep recursivo no nombra el archivo: se bloquea solo si encontraría algo en uno.
check_recursive_search() { # <patrón> <carpetas...>
  local pattern="$1" dir file; shift
  for dir in "$@"; do
    [[ "$dir" == /* ]] || dir="$CWD/$dir"
    [[ -d "$dir" ]] || continue
    while IFS= read -r file; do
      is_secret "/${file##*/}" || continue
      if grep -qiE -e "$pattern" -- "$file" 2>/dev/null || grep -qi -e "$pattern" -- "$file" 2>/dev/null; then
        block "la búsqueda mostraría líneas de ${file#"$CWD"/}. Limita la carpeta o agrega --exclude='.env*' (rg: -g '!.env*')."
      fi
    done < <(find "$dir" -maxdepth 4 \( -name node_modules -o -name .git \) -prune -o -type f -name '.env*' -print 2>/dev/null)
  done
}

check_grep() {
  local cmd="$1" all pattern="" first=1 quiet='^-[A-Za-z]*[qclL][A-Za-z]*$|^--(count|quiet|silent|files-with-matches|files-without-match|files)$'
  shift; all=" $* "
  [[ "$cmd" != rg ]] || quiet='^-[A-Za-z]*[qcl][A-Za-z]*$|^--(count|quiet|files-with-matches|files)$'
  if has '^(-e|--regexp)' "$@"; then first=0; fi
  parse '-[ABCmgtTdDjef]|--(glob|iglob|type|include|exclude|exclude-dir|max-count|context|regexp|file)' "$@"
  if [[ $first -eq 1 && ${#POS[@]} -gt 0 ]]; then
    pattern="${POS[0]}"
    ! is_secret "$pattern" || LISTED=true
  fi
  ! opts "$quiet" || return 0
  ! pos_from "$first" || block "$cmd muestra líneas de un archivo de secretos."
  if [[ "$cmd" == rg ]]; then opts '^(-u+|-\.|--hidden|--no-ignore.*)$' || return 0
  else opts '^(-[A-Za-z]*[rR][A-Za-z]*|--recursive)$' || return 0; fi
  [[ ! "$all" =~ (exclude|glob|-g)[^\ ]*[=\ ].?\.env|--include|\ -t ]] || return 0
  if [[ ${#POS[@]} -gt $first ]]; then check_recursive_search "$pattern" "${POS[@]:$first}"
  else check_recursive_search "$pattern" .; fi
}

check_find() {
  local word previous="" negated=false runs="" named=false
  for word in "$@"; do
    case "$previous" in
      -name|-iname|-path|-ipath|-wholename) $negated || ! is_secret "$word" || named=true; negated=false ;;
      -exec|-execdir|-ok) runs="$word" ;;
      *) case "$word" in !|-not) negated=true ;; -*) ;; *) ! is_secret "$word" || named=true ;; esac ;;
    esac
    previous="$word"
  done
  $named || return 0
  LISTED=true
  [[ -z "$runs" ]] || ! is_reader "$runs" || block "find muestra archivos de secretos."
}

check_container() { # docker, podman, kubectl
  local last="" word
  for word in "$@"; do last="$word"; done
  [[ "$last" != env && "$last" != printenv ]] || block "imprime las variables de entorno del contenedor."
  if has '^config$' "$@" && { [[ "${CONTAINER_CMD:-}" == docker-compose ]] || has '^compose$' "$@"; }; then
    has '^(-q|--quiet|--services|--images|--volumes|--profiles|--no-interpolate|--hash.*)$' "$@" ||
      block "'compose config' imprime los valores del .env (usa --no-interpolate)."
  fi
  while [[ $# -gt 1 ]]; do
    case "$1" in sh|bash|ash) check_nested "$@"; return ;; esac
    if is_reader "$1" && any_secret "${@:2}"; then block "lee un archivo de secretos del contenedor."; fi
    shift
  done
}

check_copy() { # cp, mv, ln: importa el origen, salvo que el destino también sea secreto
  local count
  if has '^(-t|--target-directory)' "$@"; then parse '-t|--target-directory' "$@"; count=${#POS[@]}
  else
    parse '-S' "$@"; count=$((${#POS[@]} - 1))
    [[ $count -lt 1 ]] || ! is_secret "${POS[$count]}" || return 0
  fi
  [[ $count -lt 1 ]] || ! any_secret "${POS[@]:0:$count}" || block "deja una copia del archivo de secretos con otro nombre."
}

check_filter() { # jq, yq, sed, awk: el primer argumento es un programa, no un archivo
  local cmd="$1" first=1; shift
  if [[ "$cmd" == sed ]] && has '^(-i|--in-place)' "$@"; then return 0; fi
  if [[ "$cmd" != jq && "$cmd" != yq ]] && has '^(-e|-f|--expression|--file)' "$@"; then first=0; fi
  parse '-e|-f|-F|-v|--expression|--file|--indent' "$@"
  if [[ "$cmd" == jq && "${POS[0]:-}" =~ ^(env|\$ENV)$ ]]; then block "jq imprime todas las variables de entorno."; fi
  ! pos_from "$first" || block "$cmd lee un archivo de secretos."
}
