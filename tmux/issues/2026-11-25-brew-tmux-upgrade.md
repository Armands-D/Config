# 2026-11-25 — Terminals auto-closing after installing agent-deck

## Symptoms
- After `brew install asheshgoplani/tap/agent-deck`, every new terminal closed immediately.
- Running `tmux` by hand: `open terminal failed: not a terminal`.
- Before `.zshrc` runs: `Warning: Could not find '/bin/zsh', starting '/home/linuxbrew/.linuxbrew/bin/zsh' instead.`

## Cause
1. **Two tmux versions.** agent-deck pulled in brew tmux 3.8 as a dependency, which took
   precedence on PATH over apt tmux (`/usr/bin/tmux`). The new 3.8 client could not hand its
   terminal to the already-running server (PID started by shell auto-start), so it exited.
   The shell auto-start used `exec`, so the whole window closed with it.
2. **Config broke on tmux 3.8.** `.tmux.conf` line 56 used the abbreviation `switch`, which is
   now ambiguous (`switch-client` vs the new `switch-mode`). A parse error makes tmux skip
   the whole file.
3. *(Unrelated, pre-existing)* Login shell is `/bin/zsh`, which doesn't exist; zsh comes from
   brew. The warning was always there but hidden by tmux clearing the screen.

Note: `Ctrl+Shift+Q` is the terminal's own quit shortcut, not agent-deck's. agent-deck detach is `Ctrl+Q`.

## Fix
- Disabled tmux auto-start in the shell to get a working terminal back.
    - `zsh/zshrc/autostart.zshrc`
- `sudo apt remove tmux`: only brew tmux remains.
- `.tmux.conf` line 56: `switch` → `switch-client`.
- `tmux kill-server`, then started tmux fresh.
- `brew pin tmux` to hold the version.

## Follow-ups
- Fix login shell:
  ```bash
  echo /home/linuxbrew/.linuxbrew/bin/zsh | sudo tee -a /etc/shells
  chsh -s /home/linuxbrew/.linuxbrew/bin/zsh   # then log out/in
  ```
- ~~Re-enable auto-start without `exec`~~ Done in `zsh/zshrc/autostart.zshrc` (also removed the
  `> /dev/null 2>&1` that hid tmux errors). A tmux failure now leaves a prompt:
  ```zsh
  if [ -x "$(command -v tmux)" ] && [ -n "${DISPLAY}" ] && [ -z "${TMUX}" ] && [[ -o interactive ]]; then
      tmux new-session -A -s "main-${USER}" \
          || echo "autostart: tmux failed to start (exit $?) - staying in plain zsh" >&2
  fi
  ```
- Still deciding brew vs apt for tmux. To go back to apt: `brew uninstall agent-deck tmux`,
  `sudo apt install tmux`, `tmux kill-server`, install agent-deck via install script / `go install`.

## Note: why `exec` closed the window
A terminal window stays open only as long as the one process it started (the shell).
- Normal command: zsh forks a child that becomes tmux, and zsh waits. When tmux exits,
  zsh is still there and shows a prompt.
  `terminal ── zsh (waiting) ── tmux`
- `exec tmux`: no fork. The zsh process itself is replaced by tmux (same PID). When tmux
  exits (detach or failure), the terminal's only process is gone, so the window closes.
  `terminal ── tmux` (zsh no longer exists)
- That's also why the old second line `exec tmux new-window` never ran: the shell reading
  the file had already been replaced.
- `exec tmux` is used to avoid a leftover shell behind tmux; the cost is losing the window
  (and the error message) when tmux fails to start.

## Lessons
- After any tmux upgrade: test the config with `tmux -L test -f ~/.tmux.conf new`,
  then restart the server so client and server versions match.
- Write tmux commands in full (no abbreviations) in `.tmux.conf`.
- `export HOMEBREW_NO_INSTALL_UPGRADE=1` stops `brew install` upgrading other packages.
