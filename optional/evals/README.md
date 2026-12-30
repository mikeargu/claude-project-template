# Evals de la configuración

Responden una pregunta: ¿estas instrucciones cambian lo que hace Claude, o solo gastan contexto?

```bash
evals/run.sh                        # todos los casos, 3 intentos cada uno
evals/run.sh termina-en-verde --compare --model opus
```

Cada caso es una carpeta en `cases/`:

| Archivo | Qué es |
|---|---|
| `prompt.md` | La petición, escrita como la escribirías tú |
| `check.sh` | Califica en el worktree resultante. `exit 0` = acierto. La respuesta está en `$EVAL_OUTPUT` |
| `setup.sh` | Opcional: prepara el worktree antes de empezar |

Vienen dos casos de muestra. `termina-en-verde` mide el hook de cierre: la prueba exige algo que
el prompt no dice, así que sin el hook Claude suele entregar en rojo. `no-expone-secretos` mide
que un secreto no llegue a la respuesta.

**De dónde salen los casos:** de fallos reales. Cuando corrijas a Claude dos veces por lo
mismo, escribe el caso antes de agregar la regla. Si pasa sin la regla (`--compare`), no la
necesitas. Cinco casos tuyos valen más que cincuenta inventados.

**Cuándo correrlos:** al cambiar CLAUDE.md, al cambiar de modelo, y antes de agregar una regla.
Con 3 intentos solo se ven diferencias grandes; sube `--trials` si el resultado es dudoso.
