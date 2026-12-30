# Comandos
- `./scripts/verify.sh`: lint, tipos y tests unitarios
- `pnpm dev`: servidor de desarrollo en `localhost:3000`
- `pnpm build`: build de producción. Parar `dev` antes: comparten `.next`
- `pnpm test:e2e`: Playwright; necesita `pnpm dev` corriendo
- `pnpm db:generate`: genera migraciones desde el schema de Drizzle
- `pnpm db:migrate`: aplica migraciones a la base de `DATABASE_URL`, sea cual sea
- `pnpm db:seed`: datos de ejemplo. Aborta si `DATABASE_URL` apunta a producción

# Stack
- **App:** Next.js (App Router) en Vercel
- **Datos:** PostgreSQL gestionado, con Drizzle
- **Datos en cliente:** Server Components y Server Actions; TanStack Query solo en el editor en vivo
- **Estado de UI:** Zustand; lo que deba sobrevivir a un enlace va en la URL
- **Auth:** Auth.js (enlace por correo y Google)
- **Errores:** Sentry
