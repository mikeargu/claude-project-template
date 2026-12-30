#!/usr/bin/env bash
set -uo pipefail
source "$(dirname "$0")/lib.sh"
CMD="$ROOT/project/.claude/scripts/env-names.sh"

cat > "$WORK/.env" <<'ENV'
# comentario con FALSO=1
API_KEY=s3cr3t-value
export TOKEN='otro-secreto'
EMPTY=
QUOTED_EMPTY=""
  INDENTED=hidden
PRIVATE_KEY="-----BEGIN KEY-----
MIIBODYSECRET
abc=paddingSECRET==
-----END KEY-----"
AFTER=visible-secret
ENV
out="$("$CMD" "$WORK/.env")"; rc=$?
expect_rc 0 "$rc" "termina bien"
for n in API_KEY TOKEN EMPTY QUOTED_EMPTY INDENTED PRIVATE_KEY AFTER; do expect_has "$out" "$n" "lista $n"; done
for s in s3cr3t otro-secreto hidden MIIBODYSECRET padding BEGIN visible-secret FALSO; do expect_not "$out" "$s" "no filtra $s"; done
expect_has "$out" "EMPTY (vacía)" "marca variables vacías"
expect_not "$out" "abc" "no confunde el cuerpo de una clave con una variable"
"$CMD" "$WORK/no-existe" >/dev/null 2>&1; expect_rc 1 "$?" "falla si no hay archivo"
cat > "$WORK/.env.example" <<'ENV'
API_KEY=
MISSING_ONE=
ENV
out="$("$CMD" "$WORK/.env" --missing "$WORK/.env.example")"
expect_has "$out" "MISSING_ONE" "--missing detecta la que falta"
expect_not "$out" "API_KEY" "--missing omite las presentes"
# Formatos raros: el texto de una línea de continuación nunca es un nombre
leaks() { printf "$1" > "$WORK/raro"; local o; o="$("$CMD" "$WORK/raro")"; expect_not "$o" "FAKE" "no filtra: $2"; expect_has "$o" "FIN" "sigue leyendo tras: $2"; }
leaks 'A=`l1\nFAKE1=\n`\nFIN=1\n' 'comillas invertidas'
leaks 'A="abc\\"\nFAKE2=\nend"\nFIN=1\n' 'comilla escapada'
leaks 'J="{\\"k\\": 1,\nFAKE3=1\n}"\nFIN=1\n' 'JSON entre comillas'
leaks 'my.key="x\nFAKE4=\n"\nFIN=1\n' 'nombre con punto'
leaks 'MY-KEY="x\nFAKE5=\n"\nFIN=1\n' 'nombre con guion'
leaks 'A: "x\nFAKE6=\n"\nFIN=1\n' 'estilo YAML'
leaks '\357\273\277A="x\nFAKE7=\n"\nFIN=1\n' 'BOM inicial'
(export LC_ALL=en_US.UTF-8; printf '\357\273\277A="x\nFAKE7=\n"\nFIN=1\n' > "$WORK/bom"; "$CMD" "$WORK/bom" > "$WORK/bom.out" 2>/dev/null)
expect_rc $'A\nFIN' "$(cat "$WORK/bom.out")" "BOM inicial con idioma UTF-8"
leaks 'K=-----BEGIN PRIVATE KEY-----\nMIIFAKEBODY\nFAKE8=\n-----END PRIVATE KEY-----\nFIN=1\n' 'PEM sin comillas'
leaks "A='it'\\\\''s\nFAKE9=\nz'\nFIN=1\n" 'comillas pegadas'
leaks 'A="""\nFAKE10=\n"""\nFIN=1\n' 'comillas triples'
leaks 'A=abc\\\nFAKE11=x\nFIN=1\n' 'continuación con barra'
leaks 'J={\n  "a": 1,\nFAKE12=1\n}\nFIN=1\n' 'JSON sin comillas'
printf "MSG=it's ok\r\nFIN=\r\n" > "$WORK/crlf"; expect_has "$("$CMD" "$WORK/crlf")" "FIN (vacía)" "un apóstrofo suelto no abre comillas; CRLF"
finish
