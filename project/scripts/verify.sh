#!/usr/bin/env bash
# Única definición de "está listo" en este repo. La usan las personas, el CI y el
# hook verify-on-stop, que la corre cada vez que Claude cambia código.
# Mantenla rápida (< 2 min): lint, tipos y tests unitarios. E2E y build van al CI.
#
# exit 0 = verde · exit 3 = sin configurar · cualquier otro = rojo
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

# QUÉ PONER: un comando por línea, del más rápido al más lento. Ejemplo:
#   "pnpm lint"
#   "pnpm typecheck"
#   "pnpm test"
CHECKS=(
)

if [[ ${#CHECKS[@]} -eq 0 ]]; then
  echo "scripts/verify.sh: sin configurar, agrega tus comandos en CHECKS." >&2
  exit 3
fi

for check in "${CHECKS[@]}"; do
  echo "▸ $check"
  # Un 3 del propio comando es un fallo, no "sin configurar".
  bash -o pipefail -c "$check" || { status=$?; [[ $status -ne 3 ]] || status=1; exit "$status"; }
done
[[ ! -x .claude/scripts/check-config.sh ]] || .claude/scripts/check-config.sh --quiet
echo "✓ verify en verde"
