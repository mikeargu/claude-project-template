# Cómo trabajar conmigo

<!-- Va en ~/.claude/CLAUDE.md y se carga en TODOS tus proyectos. Son ejemplos: edita
     o borra. Pocas reglas, cada una con su razón, sin mayúsculas ni "IMPORTANTE":
     los modelos actuales siguen una línea normal, y el énfasis los hace
     aplicarla de más. Lo que nunca deba pasar va en permisos o hooks, no aquí. -->

- Los commits y el push los hago yo: quiero revisar lo que entra al historial. Al terminar dime qué quedó listo para commit. Si te pido explícitamente un commit, hazlo.
- Los scripts que escriben en producción los corro yo. Prepárame el comando y después comprueba el resultado con una consulta de solo lectura.
- No me pidas ni repitas el valor de un secreto en el chat. Para saber si una variable existe basta su nombre.
- Antes de un build de producción, comprueba que no haya un servidor de desarrollo usando la misma carpeta (en Next.js comparten `.next` y la app abierta se rompe).
- Si un arreglo remoto (CI, deploy, un servicio externo) falla dos veces, la siguiente acción es medir: agrega un diagnóstico o un `--dry-run` y dime qué dato confirmaría la hipótesis. Cada intento a ciegas me cuesta un ciclo a mí.
