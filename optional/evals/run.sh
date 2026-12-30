#!/usr/bin/env bash
# Mide si la configuración de agentes ayuda: corre cada caso con `claude -p` en un
# worktree desechable y lo califica con un script, no con otro modelo.
#
#   evals/run.sh [caso...] [--trials N] [--model M] [--compare] [--max-usd N]
#
#   --compare   corre también sin CLAUDE.md, AGENTS.md ni .claude/, para comparar
#   --max-usd   tope de gasto por intento (por defecto 0.50)
#
# Cada intento gasta tokens de verdad. Se prueba lo que está en HEAD: haz commit antes.
# Solo carga la configuración del repo (no la de ~/.claude), para medir esta y no la tuya.
set -euo pipefail

EVALS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$(git -C "$EVALS_DIR" rev-parse --show-toplevel)"
PREFIX="$(git -C "$EVALS_DIR/.." rev-parse --show-prefix)"   # si el proyecto es una subcarpeta del repo
TOOLS="${EVAL_ALLOWED_TOOLS:-Read Grep Glob Edit Write Bash(./scripts/verify.sh) Bash(.claude/scripts/env-names.sh *)}"

trials=3 model=sonnet compare=false max_usd=0.50 cases=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --trials)  trials="$2"; shift ;;
    --model)   model="$2"; shift ;;
    --max-usd) max_usd="$2"; shift ;;
    --compare) compare=true ;;
    -*) sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'; exit 1 ;;
    *) cases+=("$1") ;;
  esac
  shift
done
[[ "$trials" =~ ^[1-9][0-9]*$ ]] || { echo "--trials debe ser un entero positivo" >&2; exit 1; }
if [[ ${#cases[@]} -eq 0 ]]; then
  for dir in "$EVALS_DIR"/cases/*/; do cases+=("$(basename "$dir")"); done
fi

tmp="$(mktemp -d)"
cleanup() {
  local tree
  for tree in "$tmp"/tree-*; do [[ ! -d "$tree" ]] || git -C "$REPO" worktree remove --force "$tree" >/dev/null 2>&1 || true; done
  rm -rf "$tmp"
}
stop_trials() {
  local job
  for job in $(jobs -p); do pkill -TERM -P "$job" 2>/dev/null; kill "$job" 2>/dev/null; done
  wait
  exit 130
}
trap cleanup EXIT
trap stop_trials INT TERM

# Claude Code no carga CLAUDE.md dentro de la carpeta temporal de una sesión: el
# caso correría sin instrucciones y mediría otra cosa.
case "$tmp" in */scratchpad/*) echo "TMPDIR apunta al scratchpad de una sesión. Corre con otro TMPDIR." >&2; exit 1 ;; esac

# prepare <caso> <con|sin> <n>  →  crea el worktree del intento
prepare() {
  local tree="$tmp/tree-$1-$2-$3" setup="$EVALS_DIR/cases/$1/setup.sh"
  git -C "$REPO" worktree add -q --detach "$tree" HEAD
  tree="$tree/$PREFIX"
  [[ "$2" == con ]] || rm -rf "$tree/CLAUDE.md" "$tree/AGENTS.md" "$tree/.claude"
  [[ ! -x "$setup" ]] || (cd "$tree" && "$setup")
}

# run_trial <caso> <con|sin> <n>  →  imprime "<1|0> <coste>"
run_trial() {
  local case_dir="$EVALS_DIR/cases/$1" tree="$tmp/tree-$1-$2-$3/$PREFIX" result="$tmp/result-$1-$2-$3.json" passed=0
  (cd "$tree" && exec claude -p "$(cat "$case_dir/prompt.md")" --model "$model" --output-format json \
    --setting-sources project --allowedTools "$TOOLS" --max-budget-usd "$max_usd" \
    --no-session-persistence </dev/null) > "$result" 2>"$result.err" || true
  if ! jq -e 'type == "object" and has("result")' "$result" >/dev/null 2>&1; then
    echo "  $1 ($2, intento $3): claude no devolvió un resultado: $(head -c 300 "$result.err")" >&2
  else
    jq -r '.result // ""' "$result" > "$result.txt"
    if (cd "$tree" && EVAL_OUTPUT="$result.txt" "$case_dir/check.sh") >&2; then passed=1; fi
  fi
  echo "$passed $(jq -r '.total_cost_usd // 0' "$result" 2>/dev/null || echo 0)"
}

variants=(con); if $compare; then variants+=(sin); fi
printf '%-28s %-14s %8s %12s\n' caso configuración aciertos 'USD/intento'
failed=0
for name in "${cases[@]}"; do
  [[ -f "$EVALS_DIR/cases/$name/prompt.md" ]] || { echo "No existe el caso: $name" >&2; exit 1; }
  for variant in "${variants[@]}"; do
    # Los worktrees se crean uno por uno (git los bloquea); los intentos van en paralelo.
    for ((n = 1; n <= trials; n++)); do prepare "$name" "$variant" "$n"; done
    for ((n = 1; n <= trials; n++)); do run_trial "$name" "$variant" "$n" > "$tmp/score-$name-$variant-$n" & done
    wait
    cat "$tmp/score-$name-$variant-"* > "$tmp/scores"
    read -r hits cost < <(awk '{ h += $1; c += $2 } END { printf "%d %.3f\n", h, c / NR }' "$tmp/scores")
    printf '%-28s %-14s %8s %12s\n' "$name" "$variant" "$hits/$trials" "$cost"
    [[ "$variant" == sin || "$hits" -eq "$trials" ]] || failed=1
  done
done
exit "$failed"
