---
name: feedback-instrumentar-antes-de-deducir
description: Al segundo fallo remoto sin causa cierta, medir un hecho antes de proponer otro arreglo
metadata:
  type: feedback
---

Al segundo intento fallido, instrumentar. No al quinto.

**Why:** cada conjetura equivocada cuesta un ciclo del usuario (reponer un
secret, relanzar un workflow) y puede hacerle deshacer cosas que estaban bien.

**How to apply:**
- Si un fallo remoto no se explica con certeza a la primera, la siguiente acción
  es medir: un paso de diagnóstico, un sondeo, un `--dry-run`.
- Instrumentar sin exponer secretos: solo hechos estructurales (longitud,
  prefijo, formato), ver [[feedback-nunca-grepear-secretos]].
- Un síntoma que cambia significa que avanzas, no que fallaste otra vez.
- Decir la hipótesis y qué dato la confirmaría antes de pedirle nada al usuario.
