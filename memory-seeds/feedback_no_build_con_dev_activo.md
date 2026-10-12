---
name: feedback-no-build-con-dev-activo
description: No correr el build de producción mientras el servidor de dev está levantado
metadata:
  type: feedback
---

No ejecutar el build de producción mientras el servidor de desarrollo está levantado.

**Why:** en frameworks como Next.js ambos escriben en el mismo directorio
(`.next`). El build sobrescribe lo que dev está sirviendo y el usuario ve la app
sin estilos o con errores al navegar.

**How to apply:** si hace falta un build de verificación, parar antes el dev,
correr el build y, si se vuelve a levantar dev, borrar el directorio de build
primero. Avisar al usuario de recargar en duro si tenía una pestaña abierta.
