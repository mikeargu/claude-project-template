# Comandos
- `pnpm dev` — servidor de desarrollo en `localhost:3000`
- `pnpm build` — build de producción (parar `dev` antes: comparten `.next`)
- `pnpm lint` — ESLint
- `pnpm typecheck` — `tsc --noEmit`
- `pnpm test` — Vitest (unit + integración)
- `pnpm test:e2e` — Playwright contra `localhost:3000`
- `pnpm db:generate` — genera migraciones Drizzle desde el schema
- `pnpm db:migrate` — aplica migraciones a la BD de `DATABASE_URL`
- `pnpm db:seed` — datos de ejemplo. Aborta si `DATABASE_URL` apunta a producción

# Stack técnico
- **Framework:** Next.js 15 con App Router
- **Lenguaje:** TypeScript (strict, cero `any`)
- **Estilos:** Tailwind CSS + componentes propios en `src/components/ui/`
- **Estado cliente:** Zustand (ver state-management.md)
- **Datos servidor:** Server Components + Server Actions; TanStack Query solo para el editor en vivo
- **Base de datos:** PostgreSQL 16
- **ORM:** Drizzle ORM
- **Auth:** Auth.js (email magic link + Google)
- **Deploy:** Vercel (app) + Postgres gestionado
- **Errores:** Sentry
- **CI/CD:** GitHub Actions (lint, typecheck, test en cada PR)
