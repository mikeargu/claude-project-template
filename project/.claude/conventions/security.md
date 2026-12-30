<!--
QUÉ PONER:
- La tabla de variables: solo NOMBRES, y dónde puede vivir cada una.
- El modelo de autorización del proyecto.
Lo que ya se fuerza por mecanismo no necesita prosa: settings.json y el hook
guard-secrets impiden leer archivos .env y claves.
Ver examples/acme-notes/.claude/conventions/security.md en el template.
-->

# Variables de entorno

| Variable | Cliente | Servidor / secret de deploy |
| --- | --- | --- |
| `TODO_PUBLIC_VAR` | ✅ | — |
| `TODO_SECRET` | ❌ | ✅ |

Para ver qué variables hay, sin valores: `.claude/scripts/env-names.sh .env.local`
(con `--missing .env.example` lista las que faltan). Si una credencial llega a
aparecer en la terminal o en el chat, dilo enseguida para rotarla.

# Autorización
- Sesión y permisos se comprueban en el servidor en cada operación. TODO: dónde
- Todo valor que represente un beneficio (precio, saldo, límite, rol) se calcula en el servidor; el cliente solo manda IDs.

# Logs y errores
- Sin headers `Authorization` o `Cookie`, ni bodies completos.
- Los errores de la base de datos no llegan al navegador.
