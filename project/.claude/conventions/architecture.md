<!--
QUÉ PONER:
- Árbol de carpetas solo hasta el nivel que Claude necesita para saber DÓNDE va
  cada cosa nueva (una flecha con el propósito de cada carpeta).
- Flujo de datos: por dónde entran y salen los datos, y qué capa es obligatoria
  (p. ej. "toda lectura pasa por `src/lib/db/queries.ts`").
- Límites: qué paquete puede importar a cuál.
Ver examples/acme-notes/.claude/conventions/architecture.md.
-->

# Arquitectura

```text
/
├── src/
│   ├── app/          ← TODO
│   ├── components/   ← TODO
│   └── lib/          ← TODO
├── tests/            ← TODO
├── CLAUDE.md
└── .env.local        ← variables de entorno (NO commitear)
```

## Flujo de datos
- TODO

## Límites entre capas
- TODO
