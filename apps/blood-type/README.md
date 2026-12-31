# blood-type

A 1020×700 touch-typing trainer for **US**, **US Intl (`us(altgr-intl)`)**, and **ES (Spanish QWERTY)** layouts across **ANSI** (48-key) and **ISO** (49-key) keyboards. It tracks live Hyprland keyboard layout changes, highlights the exact key, modifier, dead key, and fingers for your next keystroke in Noctalia's primary color, and drills your weakest keys per layout.

```sh
blood build blood_type.main -o apps/blood-type/blood-type   # from the workspace root
blood-type                                                  # regular window
blood-type --toggle                                         # close the running instance, or open one
blood-type --screenshot capture.png                         # US · ANSI sample capture
blood-type --screenshot es-iso.png --layout es --shape iso  # ES · ISO sample capture
```

`--window` is accepted for consistency with the suite; it changes nothing, since a regular window is already the default. `--layout auto|us|us-intl|es` and `--shape ansi|iso` optionally set the starting layout or physical shape.

## Keyboard

Plain letters and digits are always exercise text; mode, length, accent, layout, and shape shortcuts use `Ctrl`.

| Key | Action |
|---|---|
| `Ctrl+1` … `Ctrl+4` | Spanish, Code, Vim & Shell, Weak keys |
| `Ctrl+5` `Ctrl+6` `Ctrl+7` | 15 s, 30 s, phrase |
| `Ctrl+T` | toggle Base / Strict accents |
| `Ctrl+L` | cycle layout (`Auto` → `US` → `US Intl` → `ES`) |
| `Ctrl+K` | toggle physical keyboard shape (`ANSI` / `ISO`) |
| `Tab`, `Ctrl+R` | restart |
| `Ctrl+Enter` | skip to the next phrase (`Enter` also works once you finish) |
| `Esc` | counts as a keystroke when the lesson asks for it; otherwise restarts the current exercise or quits |
| `Ctrl+Q` | quit |

## Layouts & Physical Shapes

- **Auto (live Hyprland detection):** polls `hyprctl devices -j` (read-only) alongside Noctalia theme updates so pressing `Super+Space` switches the on-screen keyboard and Finger Coach live. Degrades cleanly to `US` when `hyprctl` is unavailable.
- **US / US Intl / ES:** switch manually at any time with `Ctrl+L` or the top-bar chip.
  - **ES** renders full Spanish QWERTY (`Ñ` on the home-row right pinky, `¡/¿`, `´/¨`, `º/ª`, `Ç`, AltGr coding symbols `[ ] { } \ | @ # ~`) and coaches dead keys explicitly (`´` then vowel; `Shift+´` for `¨` then `u`).
- **ANSI / ISO:** toggle with `Ctrl+K` or the top-bar chip. **ISO** renders the 49th `< >` key next to the shortened Left Shift, moves `Ç`/`\` onto the home row, and draws an inverted-L ISO Enter.

## Accents

- **Base**: type accented letters without their accents (`á` as `a`, `ñ` as `n`).
- **Strict**: accents, `ñ`, and opening marks (`¿`, `¡`) must match the text. Switch to **ES** or **US Intl** for strict accents; plain **US** surfaces a reminder when strict accents are active.

Weak keys drills use English words and code tokens. Strict accents add Spanish words so the accent and dead-key layers get real practice.

## Data

- History, per-layout weak-key counters (`US`, `US Intl`, and `ES` kept separate), and local machine preferences (`layout_pref` and `shape`) are stored in `$XDG_STATE_HOME/blood-type/stats.json` (`~/.local/state` by default). Existing v1/v2 stats files migrate cleanly into `US`.
- Closing the app mid-session, including with `--toggle`, discards that session.
- If the file cannot be read, the session stays in memory and the file is not overwritten. If it is corrupt, it is set aside as `stats.json.bak`.
- `--screenshot` uses sample data and never touches your stats file or calls `hyprctl`.
