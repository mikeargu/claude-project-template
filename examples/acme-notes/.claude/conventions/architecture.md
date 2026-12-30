# Arquitectura

## Flujo de datos
- Lecturas: Server Component → `src/lib/db/queries.ts`. Los componentes no usan SQL ni Drizzle.
- Escrituras: formulario o editor → Server Action en `src/actions/` → `requireMember()` → query.
- `src/app/api/` es solo para webhooks externos; la app no se llama a sí misma por HTTP.

## Límites entre capas
- `components/` no importa de `lib/db/`.
- `lib/db/` no importa de `components/` ni de `app/`.
- Todo chequeo de permisos pasa por `src/lib/permissions.ts`.

## Dónde va lo nuevo
- Una entidad nueva: schema y queries en `src/lib/db/`, acciones en `src/actions/<entidad>.ts`.
- Rutas con sesión en `src/app/(app)/`; sin sesión, en `src/app/(marketing)/`.
