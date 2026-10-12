# Variables de entorno

| Variable | Cliente | Servidor / secret de deploy |
| --- | --- | --- |
| `NEXT_PUBLIC_APP_URL` | ✅ | — |
| `NEXT_PUBLIC_SENTRY_DSN` | ✅ | — |
| `DATABASE_URL` | ❌ NUNCA | ✅ solo aquí |
| `AUTH_SECRET` | ❌ NUNCA | ✅ solo aquí |
| `AUTH_GOOGLE_SECRET` | ❌ NUNCA | ✅ solo aquí |
| `EMAIL_API_KEY` | ❌ NUNCA | ✅ solo aquí |

# Reglas de seguridad

## Autorización
- Toda Server Action empieza con `requireMember(workspaceId, role)` de `src/lib/permissions.ts`.
- Un enlace compartido da acceso de solo lectura a UNA nota; nunca a la carpeta ni al workspace.
- Los IDs que llegan del cliente se verifican contra el workspace de la sesión.

## Nunca confiar en el cliente
- El plan y los límites del workspace (nº de miembros, almacenamiento) se leen de la BD,
  nunca del body de la request.

## Inspeccionar archivos de entorno
- Nunca imprimir `.env.local`. Solo nombres:
  ```bash
  sed 's/=.*/=<valor>/' .env.local | grep -v '^#'
  ```

## Contenido de usuario
- El HTML de las notas se sanea en el servidor antes de guardarlo (lista blanca de etiquetas).
- Nunca `dangerouslySetInnerHTML` con contenido sin sanear.

## Logging
- Sentry con `sendDefaultPii: false`; nunca adjuntar el contenido de una nota a un evento.

## CI/CD
- Actions pineadas a SHA de 40 caracteres.
- `permissions: contents: read` al nivel superior del workflow.
- `pnpm audit --prod --audit-level=moderate` en cada PR.

## Supply chain
- Un solo `pnpm-lock.yaml` en la raíz.
- Versiones exactas (sin `^`) en `next`, `next-auth`, `drizzle-orm`.
