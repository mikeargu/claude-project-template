# Criterios de revisión

<!-- QUÉ PONER: lo lee /code-review (y Code Review en PRs). Solo lo que un revisor
     no puede deducir del código: qué es grave AQUÍ y qué ruido debe ignorar. -->

## Siempre importante
- Una operación que no comprueba sesión y permisos en el servidor.
- Un secreto en código, en un log o en una respuesta al cliente.
- TODO: lo que en este proyecto causaría un incidente (p. ej. "tocar saldos fuera de una transacción")

## Ignorar
- Formato y orden de imports: los decide el linter.
- Archivos generados: TODO (p. ej. `drizzle/`, `*.gen.ts`)
