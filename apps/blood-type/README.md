# blood-type

Entrenador de mecanografía de 1020×700 para teclado ANSI US: español, código, Vim & Shell y refuerzo de las teclas que más fallas. Resalta con el color primario de Noctalia la tecla, el modificador y los dedos de la siguiente pulsación.

```sh
blood build blood_type.main -o apps/blood-type/blood-type   # desde la raíz del workspace
blood-type                       # ventana normal
blood-type --toggle              # cierra la instancia abierta o abre una
blood-type --screenshot captura.png
```

`--window` se acepta por coherencia con la suite; no cambia nada, porque ya es el modo habitual.

## Teclado

Todas las letras y cifras sueltas son texto del ejercicio; los atajos llevan `Ctrl`.

| Tecla | Acción |
|---|---|
| `Ctrl+1` … `Ctrl+4` | Español, Código, Vim & Shell, Teclas débiles |
| `Ctrl+5` `Ctrl+6` `Ctrl+7` | 15 s, 30 s, frase |
| `Ctrl+T` | alternar tildes base / estrictas |
| `Tab`, `Ctrl+R` | reiniciar |
| `Ctrl+Enter` | saltar a la siguiente frase (al terminar, también `Enter`) |
| `Esc` | puntúa si la lección lo pide; si no, reinicia el ejercicio en curso o cierra |
| `Ctrl+Q` | cerrar |

## Datos

- El historial vive en `$XDG_STATE_HOME/blood-type/stats.json` (`~/.local/state` por defecto) y se escribe al terminar cada sesión. Si se cierra a medias, también con `--toggle`, esa sesión no cuenta.
- Si el archivo no se puede leer, la sesión queda en memoria y no lo sobrescribe. Si está dañado, se aparta como `stats.json.bak`.
- `--screenshot` usa datos de ejemplo, nunca los tuyos.
