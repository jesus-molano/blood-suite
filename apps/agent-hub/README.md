# Agent Hub

An 880×640 floating panel with two tabs: **Voice & Threads**, for managing T3 Code threads by voice (local Whisper) or text, and **Worktrees & Diffs**, for reviewing what agents have left in each repository. It replaces `t3-jarvis` and `agent-tray`.

```sh
blood build agent_hub.main -o apps/agent-hub/agent-hub   # from the workspace root
agent-hub                       # floating panel (layer-shell)
agent-hub --worktrees           # open on Worktrees & Diffs
agent-hub --toggle              # close the running instance, or open one
agent-hub --window              # regular window
agent-hub --chimes              # play a tone when dictation starts and stops
agent-hub --screenshot shot.png [voice|worktrees]
```

## Keyboard

The floating panel holds the keyboard while it is open. It never uses `Alt`, `Super` or `Ctrl+G`, which belong to Hyprland and Zellij.

| Both tabs | |
|---|---|
| `1`, `2` | Voice & Threads, Worktrees & Diffs |
| `w`, `Tab` | switch to the other tab |
| `q`, `Esc` | close |

| Voice & Threads, outside the text field | |
|---|---|
| `Space` | start / stop dictation |
| `/`, `i` | type |
| `j` `k`, `d` `u`, `g` `G` | scroll the conversation |
| `y` | copy the last reply |
| `Ctrl+1` `Ctrl+2` `Ctrl+3` | Opus, Sonnet, Haiku |
| `l` | switch dictation between ES and Auto |
| `x` | remove the linked context |

Inside the text field, `Enter` or `Ctrl+Enter` sends, and `Esc` or `Tab` leaves the field.

| Worktrees & Diffs | |
|---|---|
| `j` `k`, `↓` `↑` | repository |
| `J` `K`, `Ctrl+D` `Ctrl+U` | scroll the diff |
| `[` `]` | file |
| `c` | fold / unfold unchanged repositories |
| `r` | mark as reviewed, or remove the mark |
| `R` | reload |
| `Enter`, `n` | open a terminal or Neovim with `project-session` and close the panel |
| `Space`, `a` | use the repository as context in Voice |

## Languages

The interface is in English, but you can speak or type in any language and Jarvis replies in the same one. Dictation assumes Spanish (`ES`) by default; choose `Auto` to let Whisper detect the language. Confirmations are understood in English and Spanish.

## Linked context

Once a repository is linked, every question carries its project, branch, path, distance from the base branch, up to 20 changed files and up to 5 unpushed commits. It never includes file contents or the diff. `claude` cannot read the repository: the context helps it choose the project and threads.

## Repositories

- Reads `~/.t3/worktrees/<project>/<worktree>`, `~/.dotfiles` and `~/dev/*` without running `git` or writing to them. They are read again every 15 seconds while they are needed.
- The base branch is the remote one configured for the branch or, failing that, `origin/main`, `origin/master`, `main` or `master`. The distance is counted up to 200 commits.
- The diff is cut at 24 files or 400 lines, and the panel says so.
- Reviewed marks live in `$XDG_STATE_HOME/agent-hub/reviewed.json` and expire when the commit or the diff changes.

## Authorizing T3 Code (once)

The T3 Code MCP server requires OAuth: the address from `t3 mcp url` is not enough. Authorize it in Claude Code under the name `t3-code`, the same one the panel uses:

```sh
claude mcp add --transport http --scope user t3-code "$(t3 mcp url --json | jq -r .url)" >/dev/null
claude mcp login t3-code
```

If the panel says that Claude can't use the MCP server, this step is missing or the session has expired.

## Privacy and permissions

- The recording and the MCP config (`0600`) live in `$XDG_RUNTIME_DIR/agent-hub-<pid>/` (`0700`) and are deleted after use, including when closing with `--toggle`. If the process is killed, the next launch cleans up what is left.
- Errors from `claude` are shown without web addresses or any part of the MCP address.
- `claude` starts without its built-in tools (no shell or files) and with only the T3 Code ones.
- `t3_thread_organize` (archive, close…) is denied until you accept a confirmation question ("yes, archive them" or "sí, archívalos"). If the answer has doubts, exceptions or words it does not recognize, it asks again. Launching threads and sending messages need no confirmation.
- "Copy reply" uses `wl-copy --sensitive`, so clipboard history tools can skip it.
