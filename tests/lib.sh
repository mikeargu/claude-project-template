# Utilidades mínimas de prueba. Se usa con `source`.
# shellcheck shell=bash

# shellcheck disable=SC2034
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PASS=0
FAIL=0
WORK="$(mktemp -d)"
WORK="$(cd "$WORK" && pwd -P)"
trap 'rm -rf "$WORK"' EXIT

ok()  { PASS=$((PASS + 1)); printf '  ok    %s\n' "$1"; }
bad() { FAIL=$((FAIL + 1)); printf '  FALLA %s\n' "$1"; [[ -z "${2:-}" ]] || printf '        %s\n' "$2"; }

# expect_rc <esperado> <obtenido> <nombre> [detalle]
expect_rc() { if [[ "$1" == "$2" ]]; then ok "$3"; else bad "$3" "esperaba rc=$1, obtuvo rc=$2 ${4:-}"; fi; }

# expect_has <texto> <subcadena> <nombre>
expect_has() { if [[ "$1" == *"$2"* ]]; then ok "$3"; else bad "$3" "no contiene: $2"; fi; }
expect_not() { if [[ "$1" != *"$2"* ]]; then ok "$3"; else bad "$3" "no debía contener: $2"; fi; }

# new_repo <dir>: repo git vacío y aislado de la config del usuario
new_repo() {
  mkdir -p "$1"
  git -C "$1" init -q
  git -C "$1" config user.email test@example.com
  git -C "$1" config user.name Test
  git -C "$1" config commit.gpgsign false
}

finish() {
  printf '%s: %d ok, %d fallas\n' "$(basename "$0")" "$PASS" "$FAIL"
  [[ "$FAIL" -eq 0 ]]
}
