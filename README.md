# blood-suite

Programas de escritorio escritos en [Blood](https://github.com/anomalyco/blood) para CachyOS,
Hyprland y Noctalia, en un único workspace con dos paquetes compartidos.

```text
blood-suite/
├── workspace.blood      toolchain: "0.0.28", members: ["pkg/*", "apps/*"]
├── package.lock
├── pkg/
│   ├── cachy_kit/       sin interfaz: vale para GUI, TUI y CLI
│   └── noctalia_ui/     lo común de las ventanas
└── apps/                Etapa 2
```

## Paquetes

**`cachy_kit`** (depende de `color`)

- `palette.blood`: `Palette`, `parse_active_palette`, `is_light_surface`, `blend_rgb` y `ThemeWatch`,
  que sigue `active-palette.json` y conserva la última paleta válida. La reserva es Meridian Islands.
- `paths.blood`: `state_dir`, `config_dir`, `runtime_dir`, `active_palette_path`,
  `pending_palettes_dir`, `is_executable`, `find_app` y `resolve_helper`.
- `single.blood`: `acquire` e `InstanceLock.release`, para una sola instancia y `--toggle`.

**`noctalia_ui`** (depende de `cachy_kit`, `ui`, `ui.tokens` y `color`)

- `fonts.blood`: ranuras `FACE_*`, `load_fonts`, `load_icons` y los iconos `ICON_*`.
- `keys.blood`: `bind_ctrl`, `bind_ctrl_shift` y `bind_slash`.
- `panel.blood`: `window_theme`, `open_overlay` y `open_headless`.

## Comprobar

```sh
blood check && blood test && blood lint
```

`workspace.blood` fija el compilador `0.0.28`; `blood` cambia solo a esa versión si está instalada.

## Instancia única

```blood
let .Some(base) = cachy_kit.runtime_dir() else { return 1 }
match cachy_kit.acquire(base, "mi-app", toggle)? {
    .Owned(lock) => {
        defer lock.release()
        run()
    }
    .ToggledOff | .AlreadyRunning => {}
}
```

El bloqueo es `blood-suite-<app>.pid`, con el PID y su hora de inicio. Al retirar uno caducado se crea
además `blood-suite-<app>.pid.guard`, un archivo vacío que se queda ahí a propósito: evita que dos
lanzamientos simultáneos se borren el bloqueo entre sí.

## Añadir una app (Etapa 2)

`members` ya incluye `"apps/*"`, y Blood 0.0.28 admite que no haya ninguna, así que basta con crear la
carpeta:

1. `apps/<app>/package.blood`, sin `toolchain` ni `grants`, que solo valen en `workspace.blood`:

   ```blood
   Package {
       name: "mi_app"
       version: "0.1.0"
       entry: "mi_app.main"
       deps: [
           Dep { name: "cachy_kit" }
           Dep { name: "noctalia_ui" }
           Dep { name: "ui", source: .Blood, allow_ffi: true, allow_callbacks: ["blood_ui_live_relayout_cb"] }
       ]
   }
   ```

2. Si una dependencia trae permisos transitivos (`git`, por ejemplo), `blood pkg lock` muestra los
   `Grant` exactos. Van en `workspace.blood`, y solo cuando un miembro los use: Blood rechaza los
   sobrantes.
3. `blood pkg lock`, `blood check`, `blood test`, `blood lint` y
   `blood build mi_app.main -o apps/mi-app/mi-app`. El binario queda ignorado por Git.
