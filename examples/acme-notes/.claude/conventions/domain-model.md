# Modelo de dominio

<!-- Ejemplo de convención propia del proyecto: vocabulario y reglas de negocio
     que Claude necesita para no inventar nombres ni romper invariantes. -->

## Glosario
- **Workspace** — un equipo. Tiene un plan (`free` | `team`) y miembros.
- **Miembro** — usuario dentro de un workspace, con rol `owner` | `editor` | `viewer`.
- **Carpeta** — agrupa notas; puede anidarse hasta 3 niveles.
- **Nota** — documento con título y contenido en HTML saneado.
- **Enlace compartido** — URL pública de solo lectura para una nota.

## Reglas de negocio
- Un workspace siempre tiene al menos un `owner`.
- Plan `free`: máximo 3 miembros y 100 notas.
- Borrar una nota la manda a la papelera 30 días; luego se elimina.
- Mover una nota entre workspaces no está permitido.

## Nombres en código
- Tablas: `workspaces`, `members`, `folders`, `notes`, `share_links` (plural, snake_case).
- En TypeScript, singular PascalCase: `Workspace`, `Member`, `Folder`, `Note`, `ShareLink`.
