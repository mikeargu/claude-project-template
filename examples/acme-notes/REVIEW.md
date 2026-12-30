# Criterios de revisión

## Siempre importante
- Una Server Action sin `requireMember()`, o con un ID del cliente que no se compara con el workspace de la sesión.
- HTML de una nota que llega a la base de datos sin sanear.
- Un límite del plan leído del body de la petición.
- Contenido de notas en logs o en Sentry.

## Ignorar
- Formato y orden de imports: los decide el linter.
- `src/lib/db/migrations/`: lo genera Drizzle. Revisa el schema, no el SQL.
