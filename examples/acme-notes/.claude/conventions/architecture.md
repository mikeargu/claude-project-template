# Arquitectura

```text
/
├── src/
│   ├── app/
│   │   ├── (marketing)/   ← landing y precios, sin sesión
│   │   ├── (app)/         ← rutas con sesión: /w/[workspace]/...
│   │   └── api/           ← solo webhooks y endpoints públicos
│   ├── components/
│   │   ├── editor/        ← editor de notas
│   │   ├── workspace/     ← sidebar, selector de workspace, miembros
│   │   └── ui/            ← botones, inputs, modales
│   ├── lib/
│   │   ├── db/            ← schema Drizzle, queries, migraciones
│   │   ├── auth/          ← config de Auth.js y helpers de sesión
│   │   └── permissions.ts ← quién puede hacer qué
│   ├── actions/           ← Server Actions, una por archivo de dominio
│   └── stores/            ← stores de Zustand
├── tests/
│   ├── unit/
│   └── e2e/
└── .env.local             ← variables de entorno (NO commitear)
```

## Flujo de datos
- Lecturas: Server Component → `src/lib/db/queries.ts`. Nunca SQL ni Drizzle directo en componentes.
- Escrituras: formulario o editor → Server Action en `src/actions/` → `requireMember()` → query.
- `src/app/api/` solo para webhooks externos; la app no se llama a sí misma por HTTP.

## Límites entre capas
- `components/` no importa de `lib/db/`.
- `lib/db/` no importa de `components/` ni de `app/`.
- Todo chequeo de permisos pasa por `src/lib/permissions.ts`.
