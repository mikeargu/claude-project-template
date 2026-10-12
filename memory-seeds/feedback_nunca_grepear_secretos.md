---
name: feedback-nunca-grepear-secretos
description: Nunca imprimir archivos de secretos confiando en un regex de enmascarado; solo nombres o tests booleanos
metadata:
  type: feedback
---

Nunca pasar un archivo de secretos por `cat`/`grep`/`head` confiando en que un
`sed` de enmascarado tape el valor. Para ver qué variables hay, solo nombres:

```bash
sed 's/=.*/=<valor>/' .env.local | grep -v '^#'
```

Para comprobar un valor, un test que devuelva booleano:

```bash
grep -q "algo-esperado" .env.local && echo SI || echo NO
```

**Why:** si el regex no casa con la forma real del valor, la credencial sale
íntegra a la terminal y al log. Un enmascarado que falla es peor que no
intentarlo, porque se ejecuta con la confianza de que funcionó.

**How to apply:** antes de imprimir algo que pueda contener una credencial,
preguntarse «¿necesito el valor o solo saber si está?». Si el valor es
imprescindible, no pasa por el chat: lo usa el usuario o se usa una vía que no lo
exponga. Si aun así se escapa: decirlo de inmediato y explicar cómo rotarlo.
