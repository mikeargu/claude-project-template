<p align="center">
  <img src="docs/portada.png" alt="Claude comprueba su trabajo antes de decirte «listo». Ejemplo: agrega una función, la comprobación falla, Claude la corrige y todo funciona." width="100%">
</p>

<p align="center">
  <a href="#empezar"><b>Empezar</b></a> &nbsp;&nbsp;
  <a href="#uso-diario"><b>Uso diario</b></a> &nbsp;&nbsp;
  <a href="#dudas-frecuentes"><b>Dudas</b></a> &nbsp;&nbsp;
  <a href="examples/acme-notes"><b>Ver un ejemplo</b></a> &nbsp;&nbsp;
  <a href="docs/reference.md"><b>Detalles técnicos</b></a>
</p>

Añade esta plantilla a tu proyecto, nuevo o ya empezado. Claude Code sabrá cómo
trabajas, probará lo que hace y, si quieres, recordará dónde se quedaron.

## Qué vas a notar

| | Sin la plantilla | Con la plantilla |
|---|---|---|
| ✅ **Menos sorpresas** | Claude dice «listo» y luego descubres que algo se rompió | Se corren tus pruebas. Si algo falla, sigue arreglando; si no lo logra, te avisa |
| 📌 **Menos repetirte** | Explicas lo mismo una y otra vez | Tus reglas quedan escritas y Claude las lee siempre |
| 🗺️ **Trabajos grandes con rumbo** | Se pierden a mitad de camino | Empiezan con un plan corto que se puede comprobar punto por punto |
| 🔒 **Contraseñas más protegidas** | Una clave puede acabar en la pantalla o en GitHub | Se bloquean las formas más comunes de que eso pase |
| 🧠 **Memoria** (opcional) | Cada sesión empieza de cero | Empieza con el resumen y los pendientes de la anterior |

> Lo probamos con una tarea pequeña como la de la imagen, tres veces con cada opción y
> con el modelo Haiku 5.5. **Con la plantilla quedó bien 3 de 3 veces; sin ella, 0 de 3.**

## Empezar

Claude hace la instalación. Tú respondes sus preguntas y revisas el resultado.

**Necesitas** [Claude Code](https://code.claude.com/docs/en/quickstart),
[git](https://git-scm.com/downloads) y [jq](https://jqlang.org/download/).

### 1. Descarga la plantilla

Copia esto en tu terminal. Te servirá para todos tus proyectos.

```bash
git clone https://github.com/mikeargu/claude-project-template.git ~/claude-project-template
```

### 2. Instala el comando

Solo hace falta una vez.

```bash
~/claude-project-template/new-project.sh --skill
```

### 3. Úsalo en tu proyecto

Entra en la carpeta de tu proyecto, escribe `claude` y acepta confiar en ella cuando te lo
pregunte. Después escribe:

```text
/nuevo-proyecto
```

Claude revisa la carpeta y sabe qué toca: empezar de cero, configurar un proyecto que ya
tienes o actualizar uno que ya usa la plantilla. Te pedirá permiso para leer la plantilla y
para crear los archivos.

<details>
<summary><b>Pide lo que necesites en la misma línea</b></summary>

<br>

| Si… | Escribe |
|---|---|
| estás empezando | `/nuevo-proyecto explícame todo` |
| quieres memoria entre sesiones, guardada en Obsidian | `/nuevo-proyecto con memoria` |
| también usas Codex | `/nuevo-proyecto con Codex` |

Puedes combinarlas: `/nuevo-proyecto con memoria y Codex, explícame todo`.

</details>

<details>
<summary><b>Prefiero no instalar el comando</b></summary>

<br>

Abre Claude en tu proyecto y pega este mensaje:

```text
Configura Claude Code en este proyecto con una plantilla.

Plantilla: ~/claude-project-template
Proyecto: la carpeta en la que estamos
Idioma de los archivos: español

Lee AI_SETUP_INSTRUCTIONS.md en la plantilla y síguelo. Revisa primero el proyecto y
pregúntame solo lo que no puedas averiguar. Antes de escribir nada, muéstrame qué
archivos vas a crear. Termina cuando check-config.sh dé 0 errores y verify.sh corra mis
comprobaciones reales, y dime qué quedó pendiente. No hagas commit.
```

</details>

### 4. Responde y revisa

«No sé todavía» es una buena respuesta: queda anotado como pendiente. Para comprobar que
funcionó, abre una sesión nueva y pregunta:

```text
¿Qué sabes de este proyecto y cómo sabes que un cambio está listo?
```

## Uso diario

Para un arreglo pequeño, pídelo como siempre. Para lo demás:

| Cuando… | Escribe |
|---|---|
| vas a empezar algo grande o poco claro | `/spec` y tu idea |
| el plan está listo | en una sesión nueva: «Implementa `specs/nombre-del-plan.md`» |
| quieres una segunda opinión | `/code-review` |
| corregiste a Claude dos veces por lo mismo | «Anota esto en las trampas de `CLAUDE.md`» |
| terminas por hoy, si usas la memoria | `/compress` |

<details>
<summary><b>Cómo activar <code>/compress</code></b></summary>

<br>

Se instala una sola vez en tu equipo:

```bash
~/claude-project-template/new-project.sh --global
```

También añade unas [preferencias de ejemplo](global/CLAUDE.md) que valen para todos tus
proyectos. Léelas y cambia las que no vayan contigo. Si ya tienes las tuyas, no las toca.

</details>

## Dudas frecuentes

<details>
<summary><b>¿Puede borrar o cambiar algo mío?</b></summary>

<br>

La instalación nunca sobrescribe tus archivos. Si ya tienes uno con el mismo nombre, lo
deja como está y Claude te pregunta qué hacer. Solo añade líneas al final de tu
`.gitignore`. Aun así, haz un commit antes de empezar para ver con claridad qué se añadió.

</details>

<details>
<summary><b>¿Tengo que saber programar?</b></summary>

<br>

Necesitas poder abrir una terminal y pegar un comando. Si tu proyecto todavía no tiene
pruebas, pídele a Claude que te ayude a crear la primera: sin ninguna, la comprobación
automática no tiene qué correr.

</details>

<details>
<summary><b>¿Cuesta dinero?</b></summary>

<br>

La plantilla es gratis. Claude Code usa tu plan o tu cuenta: las instrucciones ocupan un
poco de cada sesión, y cuando una prueba falla Claude trabaja algo más para arreglarlo.

</details>

<details>
<summary><b>¿Necesito Obsidian?</b></summary>

<br>

No. Solo hace falta para la memoria entre sesiones. Lo demás funciona igual sin ella.

</details>

<details>
<summary><b>¿Funciona en Windows?</b></summary>

<br>

Está probada en Mac. Los comandos son de Bash, así que en Windows lo más seguro es usar
WSL, pero todavía no lo hemos comprobado.

</details>

<details>
<summary><b>¿Cómo la actualizo?</b></summary>

<br>

Descarga la última versión y vuelve a escribir `/nuevo-proyecto` en tu proyecto. Te muestra
qué cambiaría antes de tocar nada, y respeta lo que hayas modificado.

```bash
git -C ~/claude-project-template pull
```

</details>

<details>
<summary><b>¿Cómo la quito?</b></summary>

<br>

Pídeselo a Claude: «Quita de este proyecto lo que añadió la plantilla y muéstrame la lista
antes de borrar». Para quitar también el comando:

```bash
rm ~/.claude/skills/nuevo-proyecto
```

</details>

## Para saber más

- [Proyecto de ejemplo](examples/acme-notes): una app ficticia con todo ya rellenado.
- [Guía y solución de problemas](USER_GUIDE.md): qué hacer si algo no funciona (en inglés).
- [Referencia técnica](docs/reference.md): cómo funciona por dentro (en inglés).
- [Qué modelo usar](docs/models.md): cuándo conviene Opus, Sonnet o Haiku (en inglés).
- [Por qué está hecha así](docs/design-notes.md): cada decisión con sus fuentes (en inglés).

¿Encontraste un problema o tienes una idea? [Abre un issue](https://github.com/mikeargu/claude-project-template/issues).

Licencia [MIT](LICENSE). Proyecto independiente, sin relación con Anthropic.
