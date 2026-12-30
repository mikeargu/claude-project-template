---
paths:
  - "**/*.tsx"
  - "**/*.jsx"
  - "**/*.vue"
  - "**/*.svelte"
  - "**/*.css"
---
<!--
QUÉ PONER (borra el archivo si el proyecto no tiene UI):
- Tokens: nombre → valor → uso. Claude debe usar el token, no el valor.
- Tipografía, breakpoints y layout por tamaño.
- Qué evitar, con nombres concretos. "Que no parezca hecho por IA" no sirve: solo
  cambia un estilo por defecto por otro. Mira qué sale en el primer intento y
  agrega a la lista lo que no quieras volver a ver.
Se carga solo al tocar archivos que coincidan con `paths:`; ajústalos a tu stack.
Ver examples/acme-notes/.claude/rules/design-system.md en el template.
-->

# Tokens de color
- `TODO-token` → TODO (uso)

# Tipografía
- TODO

# Responsive
- Breakpoints: TODO
- TODO: layout en desktop y en móvil

# Accesibilidad
- Texto con contraste de 4.5:1 o más; objetivos táctiles de 44×44 px; foco visible

# Evitar
- TODO: p. ej. fondos crema, palabras en cursiva de acento en títulos, etiquetas "01/02/03", botones píldora
