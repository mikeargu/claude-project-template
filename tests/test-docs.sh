#!/usr/bin/env bash
# La documentación no apunta a archivos ni secciones que no existen.
set -uo pipefail
source "$(dirname "$0")/lib.sh"
cd "$ROOT" || exit 1

links() { grep -oE '\]\([^)]+\)|(href|src)="[^"]+"' "$1" | sed -E 's/^(\]\(|(href|src)=")//; s/[)"]$//'; }
# Igual que GitHub: minúsculas, sin puntuación, espacios a guiones.
anchors() { grep -E '^#{1,6} ' "$1" | sed -E 's/^#+ //' | tr '[:upper:] ' '[:lower:]-' | tr -d '.,:;?¿()`'; }

files="" sections=""
for doc in README.md USER_GUIDE.md AI_SETUP_INSTRUCTIONS.md docs/*.md; do
  while IFS= read -r link; do
    case "$link" in
      http*) ;;
      \#*) anchors "$doc" | grep -qxF -- "${link#\#}" || sections+="$doc: $link " ;;
      *) [[ -e "$(dirname "$doc")/${link%%#*}" ]] || files+="$doc: $link " ;;
    esac
  done < <(links "$doc")
done
expect_rc "" "$files" "los archivos enlazados existen"
expect_rc "" "$sections" "las secciones enlazadas existen"
expect_has "$(links README.md)" "docs/portada.png" "el README muestra la portada"
finish
