---
paths:
  - "src/app/api/**"
---
# Reglas del API (solo webhooks)

- Cada webhook verifica la firma del proveedor con el body crudo antes de parsearlo.
- Respuesta 2xx rápida; el trabajo pesado va a una cola o a `after()`.
- Idempotencia: guardar el ID del evento y descartar repetidos.
- Nunca devolver detalles internos en errores (sin stack, sin SQL).
