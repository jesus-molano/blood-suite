# Agent Hub

Panel flotante de 880×640 con dos pestañas: **Voz & Threads**, para gestionar threads de T3 Code por voz (Whisper local) o texto, y **Worktrees & Diffs**, para revisar lo que han dejado los agentes en cada repositorio. Sustituye a `t3-jarvis` y `agent-tray`.

```sh
blood build agent_hub.main -o apps/agent-hub/agent-hub   # desde la raíz del workspace
agent-hub                       # panel flotante (layer-shell)
agent-hub --worktrees           # abre en Worktrees & Diffs
agent-hub --toggle              # cierra la instancia abierta o abre una
agent-hub --window              # ventana normal
agent-hub --chimes              # activa los tonos de aviso al dictar
agent-hub --screenshot captura.png [voz|worktrees]
```

## Teclado

El panel flotante toma el teclado mientras está abierto. No usa `Alt`, `Super` ni `Ctrl+G`, que son de Hyprland y Zellij.

| En las dos pestañas | |
|---|---|
| `1`, `2` | Voz & Threads, Worktrees & Diffs |
| `w`, `Tab` | la otra pestaña |
| `q`, `Esc` | cerrar |

| Voz & Threads, fuera del campo | |
|---|---|
| `Espacio` | dictar / detener |
| `/`, `i` | escribir |
| `j` `k`, `d` `u`, `g` `G` | desplazar el historial |
| `y` | copiar la última respuesta |
| `Ctrl+1` `Ctrl+2` `Ctrl+3` | Opus, Sonnet, Haiku |
| `l` | alternar ES / Auto |
| `x` | quitar el contexto vinculado |

Dentro del campo, `Intro` o `Ctrl+Intro` envía, y `Esc` o `Tab` sale del campo.

| Worktrees & Diffs | |
|---|---|
| `j` `k`, `↓` `↑` | repositorio |
| `J` `K`, `Ctrl+D` `Ctrl+U` | desplazar el diff |
| `[` `]` | archivo |
| `c` | plegar / desplegar los que no tienen cambios |
| `r` | marcar como revisado |
| `R` | recargar |
| `Enter`, `n` | abrir terminal o Neovim con `project-session` y cerrar el panel |
| `Espacio`, `a` | usar el repositorio como contexto en Voz |

## Contexto vinculado

Al vincular un repositorio, cada consulta lleva su proyecto, rama, ruta, distancia a la rama base, hasta 20 archivos con cambios y hasta 5 commits sin publicar. Nunca incluye el contenido de los archivos ni el diff. `claude` no puede leer el repositorio: el contexto le sirve para elegir proyecto y threads.

## Repositorios

- Lee `~/.t3/worktrees/<proyecto>/<worktree>`, `~/.dotfiles` y `~/dev/*` sin ejecutar `git` ni escribir en ellos. Se releen cada 15 segundos mientras hacen falta.
- La rama base es la remota configurada para la rama y, si no hay, `origin/main`, `origin/master`, `main` o `master`. La distancia se cuenta hasta 200 commits.
- El diff se corta a 24 archivos o 400 líneas y lo avisa.
- Las marcas de revisado viven en `$XDG_STATE_HOME/agent-hub/reviewed.json` y caducan cuando cambia el commit o el diff.

## Autorizar T3 Code (una vez)

El servidor MCP de T3 Code exige OAuth: la dirección de `t3 mcp url` no basta. Autorízalo en Claude Code con el nombre `t3-code`, el mismo que usa el panel:

```sh
claude mcp add --transport http --scope user t3-code "$(t3 mcp url --json | jq -r .url)" >/dev/null
claude mcp login t3-code
```

Si el panel avisa de que Claude no puede usar el MCP, falta este paso o la sesión ha caducado.

## Privacidad y permisos

- La grabación y el config MCP (`0600`) viven en `$XDG_RUNTIME_DIR/agent-hub-<pid>/` (`0700`) y se borran tras usarse, también al cerrar con `--toggle`. Si el proceso muere de golpe, el siguiente arranque limpia los restos.
- Los errores de `claude` se muestran sin direcciones web ni datos de la dirección MCP.
- `claude` arranca sin herramientas propias (ni shell ni archivos) y solo con las de T3 Code.
- `t3_thread_organize` (archivar, cerrar…) está denegada hasta que aceptes una pregunta de confirmación («sí, archívalos»). Con dudas, excepciones o palabras que no reconoce, vuelve a preguntar. Lanzar threads y enviar mensajes no pide confirmación.
- «Copiar respuesta» usa `wl-copy --sensitive`, para que el historial del portapapeles pueda omitirla.
