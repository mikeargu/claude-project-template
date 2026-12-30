#!/usr/bin/env bash
# Muestra los NOMBRES de las variables de un archivo .env, nunca los valores.
#
#   env-names.sh [.env.local]                          lista nombres; marca las vacías
#   env-names.sh .env.local --missing .env.example     nombres que faltan respecto al ejemplo
set -euo pipefail

# Sigue el valor de línea en línea (comillas, claves PEM, JSON, "\" final): el texto
# de una continuación nunca se confunde con un nombre ni se imprime.
# LC_ALL=C: por bytes, para reconocer el BOM sea cual sea el idioma del sistema.
names() {
  LC_ALL=C awk '
    # Comilla que queda abierta tras leer s, si empezó con q abierta ("" = ninguna).
    function still_open(s, q,   i, c) {
      for (i = 1; i <= length(s); i++) {
        c = substr(s, i, 1)
        if (c == "\\" && q != "\047") i++
        else if (q == "" && (c == "\"" || c == "\047" || c == "`")) q = c
        else if (c == q) q = ""
      }
      return q
    }
    { sub(/\r$/, "") }
    NR == 1 { sub(/^\357\273\277/, "") }
    pem { if (/-----END/) pem = 0; next }
    json { if (/^[[:space:]]*[]}]/) json = 0; next }
    open != "" { open = still_open($0, open); next }
    continued { continued = /\\$/; next }
    /^[[:space:]]*(export[[:space:]]+)?[A-Za-z_][A-Za-z0-9_.-]*([[:space:]]*=|:[[:space:]])/ {
      match($0, /[=:]/)
      name = substr($0, 1, RSTART - 1); value = substr($0, RSTART + 1)
      sub(/^[[:space:]]*(export[[:space:]]+)?/, "", name); sub(/[[:space:]]+$/, "", name)
      sub(/^[[:space:]]+/, "", value)
      # Un apóstrofo dentro de un valor sin comillas es texto, no abre nada.
      if (value ~ /^["\047`]/) open = still_open(value, "")
      else if (value ~ /-----BEGIN/) pem = value !~ /-----END/
      else if (value ~ /^[[{][[:space:]]*$/) json = 1
      else continued = value ~ /\\$/
      bare = value; gsub(/["\047[:space:]]/, "", bare)
      print name (bare == "" ? " (vacía)" : "")
    }' "$1"
}

require() { [[ -f "$1" ]] || { echo "No existe: $1" >&2; exit 1; }; }

file="${1:-.env.local}"
require "$file"
if [[ "${2:-}" == "--missing" ]]; then
  reference="${3:-.env.example}"
  require "$reference"
  present="$(names "$file" | sed 's/ (vacía)$//')"
  names "$reference" | sed 's/ (vacía)$//' | while IFS= read -r name; do
    grep -qx -- "$name" <<<"$present" || echo "$name"
  done
else
  names "$file"
fi
