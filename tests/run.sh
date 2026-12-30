#!/usr/bin/env bash
# Corre todas las pruebas en paralelo. Solo muestra lo que falla.
set -uo pipefail
cd "$(dirname "$0")" || exit 1
out="$(mktemp -d)"; trap 'rm -rf "$out"' EXIT
pids=(); names=()
for t in test-*.sh; do
  bash "./$t" > "$out/$t" 2>&1 & pids+=($!); names+=("$t")
done
failed=0
for i in "${!pids[@]}"; do
  wait "${pids[$i]}" || failed=1
  grep -vE '^  ok ' "$out/${names[$i]}" | grep -E 'FALLA|esperaba|no contiene|no debía|fallas$|rror'
done
exit "$failed"
