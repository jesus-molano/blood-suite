# blood-suite

Blood workspace containing desktop programs for CachyOS, Hyprland, and Noctalia.

## Layout

| Path | Contents |
|---|---|
| `workspace.blood` | Compiler version (`toolchain`), workspace members, and `grants` when needed |
| `package.lock` | Pinned versions written by `blood pkg lock` and tracked in Git |
| `pkg/cachy_kit` | Noctalia palette, XDG paths, and single-instance locking. No `ui` dep: works for CLI and TUI too |
| `pkg/noctalia_ui` | Fonts, icons, keybindings, and window helpers on top of `ui` |
| `apps/*` | One package per app: `agent-hub`, `dotf-studio`, `cachy-cockpit`, `keybind-hud`, `context-deck`, `blood-type`, `clip-vault`, `desk-pad`, `hyper-wheel` |

## Commands

Run from the workspace root; they cover every member.

```sh
blood pkg lock     # after editing deps or grants
blood check        # 0 errors
blood test         # all pass
blood lint         # 0 findings, including warnings
blood build <package>.main -o apps/<app>/<app>
```

Syntax and standard library: `blood guide`, `blood guide std`, and `blood map --sig '<pattern>'`.

## Conventions

- **Reuse before creating.** Apps do not copy palette, path, lock, font, icon, or keybinding code:
  they import `cachy_kit` and `noctalia_ui`. Code needed by two apps goes into one of those
  packages (into `noctalia_ui` if it depends on `ui`).
- `cachy_kit` must not depend on `ui`.
- Workspace deps are declared by name without `source`: `Dep { name: "cachy_kit" }`.
- `toolchain` and `grants` are only valid in `workspace.blood`; Blood rejects them in member
  packages.
- **Keyboard:** never bind `Alt+*` or `Ctrl+G`, which belong to Hyprland and Zellij. Bind `Ctrl`
  via `bind_ctrl` or `bind_ctrl_shift` because Linux delivers it as `cmd`; bind `/` via `bind_slash`
  because it is `Shift+7` on Spanish keyboards.
- **Fonts:** slots 16 through 20, with `FACE_ICON = 20`. Do not define other faces on those slots.
- **Theme:** `is_light` comes from `mSurface` luminance. Noctalia writes light themes under the
  `"dark"` JSON key as well.
- **Single instance:** `acquire(runtime_dir, "<app>", toggle)`. Never pass a shared directory such
  as `/tmp`: the lock file identifies the process to send `SIGTERM`.
  Open a `StopWatch` before the window and leave the main loop on `requested()`, so that `--toggle`
  saves and cleans up like any other close.
- **Native GPU headers (`wgpu-native`):** Blood's C-header sandbox for external packages (`ui`)
  only permits headers inside the package root or system include paths (`/usr/include`,
  `/usr/local/include`), even with `-isystem`. Never provision `wgpu-native` under `$HOME` via a
  `BLOOD_CC` wrapper; install it into `/usr/local` via `scripts/install.sh`.
- Tests use `MemFs`, `Env.Test`, or `TempDir`; never touch the real `HOME` or leave processes alive.
- Code comments, UI copy, CLI output, and docs are in English.

## Git

- Work on a `feat/*` or `fix/*` branch, never directly on `main` or `master`.
- Conventional Commits: `type(scope): summary`.
- No `Co-authored-by` trailers or AI attribution lines in commits, PRs, or comments.
