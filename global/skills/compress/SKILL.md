---
name: compress
description: Guarda en la memoria del proyecto un resumen de la sesión para poder retomarla. Úsalo cuando la persona vaya a parar, o pida "guarda esto", "cierra la sesión" o "resume lo que hicimos".
---

# Compress

La entrada la leerá una sesión nueva sin acceso a esta conversación. Escríbela para que pueda seguir sin preguntar.

1. **Ubica la memoria** igual que `/resume`. Si no hay proyecto claro, pregunta antes de escribir.
2. **Escribe la entrada** en `sessions.md`, debajo del frontmatter y del comentario inicial, encima de la más reciente. No modifiques las anteriores. Omite las secciones vacías:

```markdown
## Sesión: AAAA-MM-DD HH:MM — <tema corto>

**Quick Reference**
- Temas: ...
- Resultado: qué quedó funcionando y cómo se comprobó (comando y resultado). Lo que no se probó, dicho así.
- Estado del repo: rama, commits o cambios sin commit, PR
- Siguiente paso: la primera acción concreta al volver

**Pendientes**
- [ ] ...

**Decisiones tomadas**
- <decisión>: <razón>

**Lo que no funcionó**
- <intento>: <por qué falló>

**Archivos modificados**
- `ruta/completa`: qué cambió

---
```

   "Quick Reference" y "Pendientes" van primero y cortas: son lo que se carga solo al abrir la siguiente sesión.
3. **Sin secretos**: ni valores ni fragmentos.
4. **Tamaño.** Si `sessions.md` pasa de 600 líneas, propón mover las entradas de hace más de 3 meses a `sessions-archive.md`. Hazlo solo si lo aprueban.
5. Confirma en una línea qué guardaste y la ruta del archivo.
