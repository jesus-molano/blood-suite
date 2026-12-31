# blood-suite

Workspace de Blood con los programas de escritorio para CachyOS, Hyprland y Noctalia.

## Mapa

| Ruta | Contenido |
|---|---|
| `workspace.blood` | Versión del compilador (`toolchain`), miembros y, cuando hagan falta, `grants` |
| `package.lock` | Versiones fijadas; lo escribe `blood pkg lock` y se versiona |
| `pkg/cachy_kit` | Paleta de Noctalia, rutas XDG e instancia única. Sin `ui`: sirve también a CLI y TUI |
| `pkg/noctalia_ui` | Fuentes, iconos, atajos y apertura de ventanas sobre `ui` |
| `apps/*` | Un paquete por programa (Etapa 2; todavía no hay ninguno) |

## Comandos

Desde la raíz; cubren todos los miembros.

```sh
blood pkg lock     # tras tocar deps o grants
blood check        # 0 errores
blood test         # todos pasan
blood lint         # 0 hallazgos, avisos incluidos
blood build <paquete>.main -o apps/<app>/<app>
```

Sintaxis y biblioteca estándar: `blood guide`, `blood guide std` y `blood map --sig '<patrón>'`.

## Convenciones

- **Reutiliza antes de crear.** Una app no copia paleta, rutas, bloqueo, fuentes, iconos ni atajos:
  los toma de `cachy_kit` y `noctalia_ui`. Lo que necesiten dos apps va a uno de esos paquetes; si
  depende de `ui`, a `noctalia_ui`.
- `cachy_kit` no puede depender de `ui`.
- Los paquetes del workspace se declaran por nombre y sin `source`: `Dep { name: "cachy_kit" }`.
- `toolchain` y `grants` solo valen en `workspace.blood`; Blood los rechaza en un miembro.
- **Teclado:** nunca `Alt+*` ni `Ctrl+G`, que son de Hyprland y Zellij. `Ctrl` se enlaza con
  `bind_ctrl` o `bind_ctrl_shift`, porque Linux lo entrega como `cmd`; `/`, con `bind_slash`, porque
  en el teclado español es `Shift+7`.
- **Fuentes:** ranuras 16 a 20, con `FACE_ICON = 20`. No definas otras con esos números.
- **Tema:** `is_light` sale de la luminancia de `mSurface`. Noctalia escribe también los temas claros
  bajo la clave `"dark"`.
- **Instancia única:** `acquire(runtime_dir, "<app>", toggle)`. Nunca con una carpeta compartida como
  `/tmp`: el archivo dice a qué proceso enviar SIGTERM.
- Las pruebas usan `MemFs`, `Env.Test` o `TempDir`; nunca el `HOME` real, y no dejan procesos vivos.
- Comentarios del código en inglés; textos de la interfaz en español.

## Git

- Trabaja en una rama `feat/*` o `fix/*`, nunca directamente en `main` o `master`.
- Conventional Commits: `tipo(ámbito): resumen`.
- Sin `Co-authored-by` ni ninguna atribución a IA en commits, PR o comentarios.
