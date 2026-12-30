# Variables de entorno

| Variable | Cliente | Servidor / secret de deploy |
| --- | --- | --- |
| `NEXT_PUBLIC_APP_URL` | ✅ | — |
| `NEXT_PUBLIC_SENTRY_DSN` | ✅ | — |
| `DATABASE_URL` | ❌ | ✅ |
| `AUTH_SECRET` | ❌ | ✅ |
| `AUTH_GOOGLE_SECRET` | ❌ | ✅ |
| `EMAIL_API_KEY` | ❌ | ✅ |

Para ver qué variables hay, sin valores: `.claude/scripts/env-names.sh .env.local`
(con `--missing .env.example` lista las que faltan). Si una credencial llega a
aparecer en la terminal o en el chat, dilo enseguida para rotarla.

# Autorización
- Toda Server Action empieza con `requireMember(workspaceId, role)`.
- Los IDs que llegan del cliente se verifican contra el workspace de la sesión.
- Un enlace compartido da lectura de una nota; nunca de la carpeta ni del workspace.
- El plan y sus límites se leen de la base de datos, nunca del body.

# Contenido y logs
- El HTML de las notas se sanea en el servidor antes de guardarlo, con lista blanca de etiquetas.
- Sentry con `sendDefaultPii: false`; el contenido de una nota nunca va en un evento.
