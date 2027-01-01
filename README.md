# blood-suite

Desktop programs written in [Blood](https://github.com/anomalyco/blood) for CachyOS, Hyprland, and
Noctalia, organized in a single workspace with two shared packages.

```text
blood-suite/
├── workspace.blood      toolchain: "0.0.28", members: ["pkg/*", "apps/*"]
├── package.lock
├── pkg/
│   ├── cachy_kit/       headless helpers for GUI, TUI, and CLI
│   └── noctalia_ui/     shared window, font, icon, and keybinding helpers
└── apps/
    ├── agent-hub/       voice, T3 threads, and Git worktrees/diffs
    ├── dotf-studio/     dotfiles hub and Noctalia appearance studio
    ├── cachy-cockpit/   AI quotas, desktop mode, scanout, audio, and local ports
    ├── keybind-hud/     searchable and runnable keybind HUD
    ├── context-deck/    screenshot and snippet light table for AI prompts
    ├── blood-type/      ANSI US, code, Vim, and Spanish typing trainer
    ├── clip-vault/      permanent snippets and live clipboard transforms
    ├── desk-pad/        persistent floating scratchpad and exact calculator
    └── hyper-wheel/     transparent Wayland radial launcher for the 8 apps above
```

## Shared packages

**`cachy_kit`** (depends on `color`)

- `palette.blood`: `Palette`, `parse_active_palette`, `is_light_surface`, `blend_rgb`, and
  `ThemeWatch`, which tracks `active-palette.json` and keeps the last valid palette. Fallback is
  `MeridianIslands`.
- `paths.blood`: `state_dir`, `config_dir`, `runtime_dir`, `active_palette_path`,
  `pending_palettes_dir`, `is_executable`, `find_app`, and `resolve_helper`.
- `single.blood`: `acquire` and `InstanceLock.release`, for single-instance locking and `--toggle`.
- `stop.blood`: `StopWatch`, which turns the `SIGTERM` of `--toggle` into a normal close.

**`noctalia_ui`** (depends on `cachy_kit`, `ui`, `ui.tokens`, and `color`)

- `fonts.blood`: `FACE_*` slots, `load_fonts`, `load_icons`, and `ICON_*` constants.
- `keys.blood`: `bind_ctrl`, `bind_ctrl_shift`, and `bind_slash`.
- `panel.blood`: `window_theme`, `open_overlay`, and `open_headless`.

## Check and build

```sh
blood check && blood test && blood lint
blood build <package>.main -o apps/<app>/<app>
./scripts/install.sh    # builds and installs all 9 binaries to ~/.local/bin (override with BINDIR)
```

`workspace.blood` pins compiler `0.0.28`; `blood` switches to that version automatically when it is
installed. On Linux `x86_64`, `./scripts/install.sh` fetches Blood packages and installs
`wgpu-native` v29 into `/usr/local` (plus `/etc/ld.so.conf.d/wgpu-native.conf` and `ldconfig`,
via `pkexec` or `sudo`) when it is not already present system-wide, since Blood's C-header sandbox
only permits system include roots for external packages. Compiled binaries and `*.png` captures are
ignored by Git.

## Single instance

```blood
let .Some(base) = cachy_kit.runtime_dir() else { return 1 }
match cachy_kit.acquire(base, "my-app", toggle)? {
    .Owned(lock) => {
        defer lock.release()
        run()
    }
    .ToggledOff | .AlreadyRunning => {}
}
```

The lock file is `blood-suite-<app>.pid`, containing the PID and its start time. When reclaiming a
stale lock, `acquire` also creates `blood-suite-<app>.pid.guard`, an empty file left in place on
purpose so two concurrent launches cannot delete each other's lock.

`--toggle` sends `SIGTERM`, which would end the program without its cleanup. Watch it from before the
window opens and leave the main loop when asked:

```blood
let stop = cachy_kit.StopWatch.open()
defer stop.close()
loop {
    if stop.requested() { break }
    // …
}
```

## Adding an app

`members` already includes `"apps/*"`, so creating a folder is enough:

1. Create `apps/<app>/package.blood`, without `toolchain` or `grants` (those belong only in
   `workspace.blood`):

   ```blood
   Package {
       name: "my_app"
       version: "0.1.0"
       entry: "my_app.main"
       deps: [
           Dep { name: "cachy_kit" }
           Dep { name: "noctalia_ui" }
           Dep { name: "ui", source: .Blood, allow_ffi: true, allow_callbacks: ["blood_ui_live_relayout_cb"] }
       ]
   }
   ```

2. If a dependency requires transitive permissions (such as `git`), `blood pkg lock` prints the
   exact `Grant` entries. Place them in `workspace.blood` only while a member uses them: Blood
   rejects unused grants.
3. Run `blood pkg lock`, `blood check`, `blood test`, `blood lint`, and
   `blood build my_app.main -o apps/my-app/my-app`.
