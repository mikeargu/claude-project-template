---
paths:
  - "src/stores/**"
  - "src/components/**"
---
# Estado — qué vive dónde

| Tipo de estado | Dónde | Ejemplo |
|---|---|---|
| Datos del servidor | Server Components (o TanStack Query en el editor) | lista de notas, miembros |
| Estado de UI global | Zustand | sidebar abierto, modal activo |
| Estado de URL | search params | carpeta seleccionada, búsqueda, orden |
| Formularios | React Hook Form + Zod | ajustes del workspace |

# Stores de Zustand (`src/stores/`)
- `ui` — `sidebarOpen`, `activeModal`, `toggleSidebar()`, `openModal(id)`
- `editor` — `dirty: boolean`, `lastSavedAt: Date | null`, `markSaved()`

# Reglas
- No copiar datos del servidor a Zustand; se leen donde se usan.
- Todo lo que deba sobrevivir a un enlace compartido va en la URL, no en un store.
- El autosave del editor llama a la Server Action `saveNote` con debounce de 1 s.
