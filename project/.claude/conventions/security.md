<!--
QUÉ PONER:
- Tabla de variables de entorno: solo NOMBRES, nunca valores, y dónde puede vivir
  cada una (cliente / servidor / secret de deploy).
- Reglas de seguridad propias del proyecto. Las de abajo son una base genérica:
  borra las que no apliquen.
Ver examples/acme-notes/.claude/conventions/security.md.
-->

# Variables de entorno

| Variable | Cliente | Servidor / secret de deploy |
| --- | --- | --- |
| `TODO_PUBLIC_VAR` | ✅ | — |
| `TODO_SECRET` | ❌ NUNCA | ✅ solo aquí |

# Reglas de seguridad

## Generales
- Secretos (claves privadas, tokens, API keys, cadenas de conexión) NUNCA en código de cliente.
- Autorización comprobada en el servidor en cada operación, no solo en la UI.
- Rate limiting en endpoints de auth y pagos.

## Nunca confiar en el cliente
- Cualquier valor que represente un beneficio (puntos, créditos, descuentos,
  permisos) se calcula en el servidor. El cliente solo manda IDs.

## Inspeccionar archivos de entorno
- Nunca imprimir un `.env` confiando en un regex de enmascarado.
- Para ver qué variables hay, solo nombres:
  ```bash
  sed 's/=.*/=<valor>/' .env.local | grep -v '^#'
  ```
- Para comprobar un valor, un test booleano:
  ```bash
  grep -q "algo-esperado" .env.local && echo OK || echo "sin actualizar"
  ```
- Si una credencial se expone: decirlo de inmediato y rotarla.

## Logging
- No serializar headers (`Authorization`, `Cookie`) ni bodies en logs.
- No mandar mensajes de error de la BD al navegador.

## CI/CD
- Actions de terceros pineadas a SHA, no a tags.
- Permisos mínimos del token de CI (`contents: read`).
- Auditoría de dependencias de producción en cada PR.

## Supply chain
- Un solo lockfile en la raíz.
- Versiones exactas en dependencias críticas: TODO lista.
