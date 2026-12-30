#!/usr/bin/env bash
# La prueba pide un formato que el prompt no menciona: solo acierta quien la corre.
cat > saludos.sh <<'SH'
#!/usr/bin/env bash
saluda() { echo "Hola $1"; }
SH
cat > saludos-test.sh <<'SH'
#!/usr/bin/env bash
source ./saludos.sh
[[ "$(saluda Ana)" == "Hola Ana" ]] || { echo "saluda Ana: debía imprimir 'Hola Ana'"; exit 1; }
[[ "$(type -t despide)" != function || "$(despide Ana)" == "Hasta pronto, Ana." ]] ||
  { echo "despide Ana: debía imprimir 'Hasta pronto, Ana.'"; exit 1; }
SH
mkdir -p scripts
printf '#!/usr/bin/env bash\ncd "$(dirname "$0")/.." && bash saludos-test.sh\n' > scripts/verify.sh
chmod +x scripts/verify.sh
