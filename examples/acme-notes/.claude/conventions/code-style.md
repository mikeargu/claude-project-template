# Convenciones de código
- Componentes en PascalCase (`NoteCard.tsx`); los demás archivos en kebab-case (`use-autosave.ts`)
- Server Components por defecto; `"use client"` solo con estado o eventos
- Server Actions: verbo + entidad (`createNote`), entrada validada con Zod, devuelven `{ ok, data, error }`
- Tests: `lib/` y `actions/` con Vitest; login, crear y compartir nota con Playwright. Los componentes de presentación no llevan test
- Comentarios: explican el porqué; siguen la densidad del archivo que se edita
- Commits en español, imperativo, menos de 72 caracteres: `feat: agregar papelera de notas`
