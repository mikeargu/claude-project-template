#!/usr/bin/env bash
# Instala o actualiza la configuración de Claude Code en un repo.
#
#   new-project.sh <repo> <slug> [opciones]    instala en un repo
#   new-project.sh <repo> --upgrade            trae mejoras del template a un repo ya configurado
#   new-project.sh --skill                     una vez por máquina: comando /nuevo-proyecto en Claude Code
#   new-project.sh --global                    una vez por máquina: preferencias y skills en ~/.claude
#
#   --vault             crea la memoria en ~/Documents/Obsidian Vault/Areas/Work/Projects/<slug>/
#   --vault-root <dir>  igual que --vault, en otra carpeta
#   --codex             instala también AGENTS.md
#   --evals             instala evals/ para medir si la configuración ayuda
#   --dry-run           muestra lo que haría, sin escribir
#
# Nunca sobrescribe tus archivos. --upgrade solo reemplaza los que son del template
# (hooks, scripts, skills, agentes) y que no hayas modificado.

set -euo pipefail

TEMPLATE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_HOME="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
MANIFEST=".claude/.template-manifest"
# Archivos del template: se actualizan con --upgrade. Todo lo demás es tuyo.
OWNED='^(\.claude/(hooks|scripts|skills|agents)/|evals/run\.sh$)'

usage() { sed -n '2,/^$/p' "$0" | sed 's/^# \{0,1\}//'; exit "${1:-1}"; }
die() { echo "$1" >&2; exit 1; }

REPO_DIR="" SLUG="" VAULT_ROOT="$HOME/Documents/Obsidian Vault/Areas/Work/Projects"
WITH_VAULT=false WITH_CODEX=false WITH_EVALS=false DRY_RUN=false MODE=install

while [[ $# -gt 0 ]]; do
  case "$1" in
    --vault)      WITH_VAULT=true ;;
    --vault-root) [[ $# -ge 2 ]] || usage; WITH_VAULT=true; VAULT_ROOT="${2%/}"; shift ;;
    --codex)      WITH_CODEX=true ;;
    --evals)      WITH_EVALS=true ;;
    --dry-run)    DRY_RUN=true ;;
    --upgrade)    MODE=upgrade ;;
    --global)     MODE=global ;;
    --skill)      MODE=skill ;;
    -h|--help)    usage 0 ;;
    --memory)     die "--memory ya no existe: las preferencias valen para todos tus proyectos. Usa: new-project.sh --global" ;;
    -*)           echo "Opción desconocida: $1" >&2; usage ;;
    *)            if [[ -z "$REPO_DIR" ]]; then REPO_DIR="$1"; elif [[ -z "$SLUG" ]]; then SLUG="$1"; else usage; fi ;;
  esac
  shift
done

created=() updated=() kept=() notes=()

command -v git >/dev/null 2>&1 || die "Falta 'git'."
VAULT_ROOT="${VAULT_ROOT/#\~/$HOME}"
[[ "$VAULT_ROOT" == /* ]] || VAULT_ROOT="$PWD/$VAULT_ROOT"

# Desde la carpeta del template: así no depende de que el repo de destino esté sano.
hash_of() { env -u GIT_DIR git -C "$TEMPLATE_DIR" hash-object --no-filters "$1"; }
sed_escape() { printf '%s' "$1" | sed 's/[\\|&]/\\&/g'; }
tilde() { case "$1" in "$HOME"/*) printf '~/%s' "${1#"$HOME"/}" ;; *) printf '%s' "$1" ;; esac; }

# drop_block / keep_block: bloques opcionales marcados con <!-- nombre:start/end -->
drop_block() { printf '/<!-- %s:start -->/,/<!-- %s:end -->/d;' "$1" "$1"; }
keep_block() { printf '/<!-- %s:(start|end) -->/d;' "$1"; }

render() {
  local blocks=""
  if $WITH_CODEX; then blocks+="$(keep_block agents)"; else blocks+="$(drop_block agents)"; fi
  if $WITH_VAULT; then blocks+="$(keep_block memory)"; else blocks+="$(drop_block memory)"; fi
  sed -E -e "$blocks" \
    -e "s|\\{\\{PROJECT\\}\\}|$(sed_escape "$PROJECT")|g" \
    -e "s|\\{\\{SLUG\\}\\}|$SLUG|g" \
    -e "s|\\{\\{DATE\\}\\}|$(date +%Y-%m-%d)|g" \
    -e "s|\\{\\{MEMORY_DIR\\}\\}|$(sed_escape "$(tilde "$VAULT_ROOT/$SLUG")")|g" "$1"
}

# unsafe_target <raíz> <destino>: imprime por qué no se debe escribir ahí, o nada.
unsafe_target() {
  local dir real root
  [[ ! -L "$2" ]] || { echo "es un enlace"; return; }
  dir="$(dirname "$2")"
  while [[ ! -e "$dir" && ! -L "$dir" ]]; do dir="$(dirname "$dir")"; done
  [[ -d "$dir" ]] || { echo "$dir no es una carpeta"; return; }
  root="$1"; while [[ ! -d "$root" ]]; do root="$(dirname "$root")"; done
  root="$(cd "$root" && pwd -P)"; real="$(cd "$dir" && pwd -P)"
  [[ "$real/" == "${root%/}/"* ]] || echo "su carpeta es un enlace a fuera del repo: $real"
}

# write_file <origen> <destino> <render|copy>
write_file() {
  $DRY_RUN && return 0
  mkdir -p "$(dirname "$2")"
  if [[ "$3" == render ]]; then render "$1" > "$2"; else cat "$1" > "$2"; fi
  if [[ -x "$1" ]]; then chmod +x "$2"; fi
}

# copy_new <carpeta-origen> <carpeta-destino>: copia sin sobrescribir.
copy_new() {
  local src rel mode problem
  while IFS= read -r -d '' src; do
    rel="${src#"$1"/}"
    [[ "$rel" != AGENTS.md ]] || $WITH_CODEX || continue
    problem="$(unsafe_target "$2" "$2/$rel")"
    if [[ -n "$problem" ]]; then kept+=("$2/$rel ($problem)"); continue; fi
    if [[ -e "$2/$rel" ]]; then kept+=("$2/$rel"); continue; fi
    mode=render; [[ ! "$rel" =~ $OWNED ]] || mode=copy
    write_file "$src" "$2/$rel" "$mode"
    created+=("$2/$rel")
  done < <(find "$1" -type f ! -name .DS_Store -print0 | sort -z)
}

owned_files() { (cd "$1" && find . -type f ! -name .DS_Store | sed 's|^\./||' | grep -E "$OWNED" | sort); }

manifest_hash() { [[ ! -f "$REPO_DIR/$MANIFEST" ]] || awk -v f="$1" '{ h = $1; sub(/^[^ ]+  /, "") } $0 == f { print h }' "$REPO_DIR/$MANIFEST"; }

# Registra el hash de cada archivo del template que está intacto en el repo.
write_manifest() {
  local root rel previous lines=""
  $DRY_RUN && return 0
  [[ -d "$REPO_DIR/.claude" && -z "$(unsafe_target "$REPO_DIR" "$REPO_DIR/$MANIFEST")" ]] || return 0
  for root in "$TEMPLATE_DIR/project" "$TEMPLATE_DIR/optional"; do
    while IFS= read -r rel; do
      [[ -f "$REPO_DIR/$rel" ]] || continue
      if cmp -s "$root/$rel" "$REPO_DIR/$rel"; then
        lines+="$(hash_of "$root/$rel")  $rel"$'\n'
      else
        previous="$(manifest_hash "$rel")"
        [[ -z "$previous" ]] || lines+="$previous  $rel"$'\n'
      fi
    done < <(owned_files "$root")
  done
  printf '%s' "$lines" > "$REPO_DIR/$MANIFEST"
}

merge_gitignore() {
  local target="$REPO_DIR/.gitignore" line missing=""
  while IFS= read -r line; do
    [[ -n "$line" && "$line" != \#* ]] || continue
    # La excepción de .env.example tiene que ir después de .env.*, aunque ya estuviera antes.
    if [[ "$line" == '!.env.example' && "$missing" == *$'.env.*\n'* ]] ||
       ! grep -qxF -- "$line" "$target" 2>/dev/null; then
      missing+="$line"$'\n'
    fi
  done < "$TEMPLATE_DIR/gitignore.snippet"
  [[ -n "$missing" ]] || return 0
  # Lo mismo con las excepciones propias del usuario (!.env.test): la última regla gana.
  if [[ -f "$target" && "$missing" == *$'.env.*\n'* ]]; then
    while IFS= read -r line; do
      [[ $'\n'"$missing" == *$'\n'"$line"$'\n'* ]] || missing+="$line"$'\n'
    done < <(grep '^!\.env' "$target" || true)
  fi
  if [[ -f "$target" ]]; then updated+=("$target (líneas agregadas al final)"); else created+=("$target"); fi
  $DRY_RUN || printf '\n# Claude Code y secretos (claude-project-template)\n%s' "$missing" >> "$target"
}

check_environment() {
  local hook
  command -v jq >/dev/null 2>&1 || notes+=("Falta 'jq': los hooks lo necesitan (brew install jq / apt install jq).")
  if ! git -C "$REPO_DIR" rev-parse --git-dir >/dev/null 2>&1; then
    notes+=("No es un repo git: el hook verify-on-stop no actúa hasta que corras 'git init'.")
  elif git -C "$REPO_DIR" check-ignore -q .claude/settings.json; then
    notes+=("Tu .gitignore ignora .claude/: la configuración no llegará a otros equipos ni a los worktrees.")
  fi
  [[ -f "$REPO_DIR/.claude/settings.json" ]] || return 0
  for hook in guard-secrets verify-on-stop session-context; do
    grep -q "$hook" "$REPO_DIR/.claude/settings.json" ||
      notes+=("Tu settings.json no conecta el hook $hook: cópialo de $TEMPLATE_DIR/project/.claude/settings.json")
  done
}

upgrade_owned() {
  local root rel dst problem original
  for root in "$TEMPLATE_DIR/project" "$TEMPLATE_DIR/optional"; do
    while IFS= read -r rel; do
      dst="$REPO_DIR/$rel"
      [[ "$rel" != evals/* || -f "$dst" ]] || continue
      problem="$(unsafe_target "$REPO_DIR" "$dst")"
      original="$(manifest_hash "$rel")"
      if [[ -n "$problem" ]]; then
        kept+=("$dst ($problem)")
      elif [[ ! -e "$dst" ]]; then
        write_file "$root/$rel" "$dst" copy; created+=("$dst")
      elif cmp -s "$root/$rel" "$dst"; then
        continue
      elif [[ -n "$original" && "$(hash_of "$dst")" == "$original" ]]; then
        write_file "$root/$rel" "$dst" copy; updated+=("$dst")
      else
        kept+=("$dst (modificado por ti; compáralo con $root/$rel)")
      fi
    done < <(owned_files "$root")
  done
}

list() { # list <título> <signo> <elementos...>
  local title="$1" sign="$2" item; shift 2
  [[ $# -gt 0 ]] || return 0
  printf '\n%s (%d):\n' "$title" "$#"
  for item in "$@"; do printf '  %s %s\n' "$sign" "$item"; done
}

report() {
  if $DRY_RUN; then echo "[dry-run] no se escribió nada."; fi
  list "Creados" + ${created[@]+"${created[@]}"}
  list "Actualizados" "~" ${updated[@]+"${updated[@]}"}
  list "Ya existían, no se tocaron" = ${kept[@]+"${kept[@]}"}
  list "Atención" ! ${notes[@]+"${notes[@]}"}
}

# Enlaza la skill en vez de copiarla: así 'git pull' en la plantilla también la actualiza.
install_skill() {
  local source="$TEMPLATE_DIR/skill/nuevo-proyecto" link="$CLAUDE_HOME/skills/nuevo-proyecto"
  # Es nuestro si es un enlace a una plantilla, aunque ya no exista porque la moviste.
  if [[ -L "$link" && "$(readlink "$link")" == */skill/nuevo-proyecto && ( ! -e "$link" || -f "$link/estado.sh" ) ]]; then
    :
  elif [[ -e "$link" || -L "$link" ]]; then
    die "Ya tienes otra skill en $link y no la toco. Muévela o cámbiale el nombre y vuelve a intentarlo."
  fi
  if $DRY_RUN; then echo "[dry-run] enlazaría $link → $source"; return 0; fi
  mkdir -p "$CLAUDE_HOME/skills"
  ln -sfn "$source" "$link"
  printf 'Listo. Abre Claude en la carpeta de tu proyecto y escribe /nuevo-proyecto\n'
  printf 'No muevas %s: la skill la usa desde ahí. Si la mueves, repite este comando.\n' "$(tilde "$TEMPLATE_DIR")"
}

if [[ $MODE == skill ]]; then install_skill; exit 0; fi

if [[ $MODE == global ]]; then
  PROJECT="" SLUG=""
  copy_new "$TEMPLATE_DIR/global" "$CLAUDE_HOME"
  report
  printf '\nRevisa %s: son preferencias de ejemplo y valen para todos tus proyectos.\n' "$(tilde "$CLAUDE_HOME/CLAUDE.md")"
  exit 0
fi

[[ -n "$REPO_DIR" ]] || usage
[[ -d "$REPO_DIR" ]] || die "No existe el directorio: $REPO_DIR"
REPO_DIR="$(cd "$REPO_DIR" && pwd)"
PROJECT="$(basename "$REPO_DIR")"

if [[ $MODE == upgrade ]]; then
  upgrade_owned
  write_manifest
  check_environment
  report
  printf '\nTus archivos (CLAUDE.md, convenciones, reglas, settings.json) no se tocan. Revisa con git diff.\n'
  exit 0
fi

[[ -n "$SLUG" ]] || usage
[[ "$SLUG" =~ ^[a-z0-9][a-z0-9-]*$ ]] || die "Slug inválido '$SLUG': solo minúsculas, números y guiones."

copy_new "$TEMPLATE_DIR/project" "$REPO_DIR"
if $WITH_EVALS; then copy_new "$TEMPLATE_DIR/optional" "$REPO_DIR"; fi
if $WITH_VAULT; then copy_new "$TEMPLATE_DIR/obsidian" "$VAULT_ROOT/$SLUG"; fi
merge_gitignore
write_manifest
check_environment
report

cat <<NEXT

Siguientes pasos:
  1. Rellena los TODO de CLAUDE.md, REVIEW.md y .claude/ (borra lo que no aplique).
  2. Pon tus comandos en scripts/verify.sh: sin eso, el hook de cierre no hace nada.
  3. Corre .claude/scripts/check-config.sh y luego abre Claude en el repo.
NEXT
