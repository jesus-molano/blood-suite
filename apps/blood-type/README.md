# blood-type

A 1020×700 typing trainer for ANSI US keyboards: Spanish, code, Vim & Shell, and extra practice for the keys you miss most. It highlights the key, modifier, and fingers for your next keystroke in Noctalia's primary color.

```sh
blood build blood_type.main -o apps/blood-type/blood-type   # from the workspace root
blood-type                       # regular window
blood-type --toggle              # close the running instance, or open one
blood-type --screenshot capture.png
```

`--window` is accepted for consistency with the suite; it changes nothing, since a regular window is already the default.

## Keyboard

Plain letters and digits are always exercise text; mode, length, and accent shortcuts use `Ctrl`.

| Key | Action |
|---|---|
| `Ctrl+1` … `Ctrl+4` | Spanish, Code, Vim & Shell, Weak keys |
| `Ctrl+5` `Ctrl+6` `Ctrl+7` | 15 s, 30 s, phrase |
| `Ctrl+T` | toggle Base / Strict accents |
| `Tab`, `Ctrl+R` | restart |
| `Ctrl+Enter` | skip to the next phrase (`Enter` also works once you finish) |
| `Esc` | counts as a keystroke when the lesson asks for it; otherwise restarts the current exercise or quits |
| `Ctrl+Q` | quit |

## Accents

- **Base**: type accented letters without their accents (`á` as `a`, `ñ` as `n`).
- **Strict**: accents, `ñ`, and opening marks (`¿`, `¡`) must match the text. This requires the `us(altgr-intl)` layout or a Compose key.

Weak keys drills use English words and code tokens. Strict accents add Spanish words, since those are what train the AltGr layer.

## Data

- History is stored in `$XDG_STATE_HOME/blood-type/stats.json` (`~/.local/state` by default) and written when each session ends. Closing the app mid-session, including with `--toggle`, discards that session.
- If the file cannot be read, the session stays in memory and the file is not overwritten. If it is corrupt, it is set aside as `stats.json.bak`.
- `--screenshot` uses sample data, never yours.
