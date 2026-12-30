---
paths:
  - "**/*.tsx"
  - "**/*.css"
---
# Tokens de color (Tailwind custom)
- `surface` → #FAFAF7 (fondo principal)
- `surface-raised` → #FFFFFF (tarjetas, modales)
- `ink` → #1C1B19 (texto principal)
- `ink-muted` → #6B6862 (texto secundario)
- `accent` → #2F6FEB (CTAs, enlaces, selección)
- `success` → #1F8A5B (guardado, compartido)
- `danger` → #D14343 (borrar, errores)
- `border` → #E6E3DC (bordes sutiles)

# Tipografía
- Interfaz: Inter (400, 500, 600)
- Contenido de notas: Source Serif 4 (400, 600)
- Código dentro de notas: JetBrains Mono

# Responsive
- Breakpoints: `sm`(640px) `md`(768px) `lg`(1024px)
- Desktop (lg+): sidebar de carpetas 260px + editor centrado max-w-3xl
- Mobile (<lg): sidebar como drawer, editor full-width con padding-x-4

# Accesibilidad
- Contraste mínimo 4.5:1 para texto (usar `ink` sobre `surface`, nunca `ink-muted` en texto pequeño)
- Touch targets: mínimo 44×44px en móvil
- Foco visible en todo elemento interactivo (`ring-2 ring-accent`)

# Evitar
- Fondos crema más oscuros que `surface`, degradados y sombras de color
- Palabras en cursiva o de color dentro de un título
- Etiquetas numeradas ("01 / 02") y texto monoespaciado fuera del código
- Botones píldora: el radio es siempre `rounded-md`
