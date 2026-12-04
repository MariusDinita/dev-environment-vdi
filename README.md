# dev-environment-vdi

Rebuild a no-admin Windows VDI dev environment from one command. Built for a VDI that resets
each night: portable VS Code, portable git, your settings, keybindings, and extensions, all
recreated from this repo.

## The one-liner (run after each nightly reset)

Needs only PowerShell and internet. No admin, no git, nothing pre-installed.

```powershell
irm https://raw.githubusercontent.com/MariusDinita/dev-environment-vdi/main/bootstrap.ps1 | iex
```

What it does:

1. Downloads this repo.
2. Installs portable VS Code (latest stable x64) to `%USERPROFILE%\dev-tools\code`.
3. Installs portable MinGit and puts it on PATH.
4. Copies `settings.json` and `keybindings.json` into VS Code's user folder (`%APPDATA%\Code\User`).
5. Installs every extension in `extensions.txt`.
6. Creates a Desktop shortcut for VS Code.
7. Offers to set up your SSH key + config (the interactive Notepad step). Press Enter to do it,
   `n` to skip; add `-SkipSsh` to the run to skip the prompt entirely.

If you have a persistent drive that survives the reset, point the tools there so restore skips
the big VS Code re-download:

```powershell
$env:DEVENV_ROOT = 'D:\dev-tools'
irm https://raw.githubusercontent.com/MariusDinita/dev-environment-vdi/main/bootstrap.ps1 | iex
```

## Updating your config (when you change settings or add extensions)

Do this from a local clone, a few times a month, not every night:

```powershell
git clone https://github.com/MariusDinita/dev-environment-vdi
cd dev-environment-vdi
$env:GITHUB_TOKEN = 'ghp_yourtoken'   # PAT with Contents: read+write on this repo
.\export.ps1
```

`export.ps1` reads your live VS Code settings/keybindings/extensions and commits + pushes them
back here. Next nightly restore picks them up automatically.

## Linux VM (dotfiles, herdr, agent skills, SSH)

Everything for the Linux box lives in `linux/`, separate from the Windows scripts above.
Clone once, then run the pieces you need:

```bash
git clone https://github.com/MariusDinita/dev-environment-vdi
```

### 1. Dotfiles + tmux plugins

```bash
bash dev-environment-vdi/linux/restore.sh
```

Backs up any existing `.bashrc`/`.tmux.conf`, copies the repo's versions into `~` (the `.bashrc`
carries nvm, the git-prompt fallback, `EDITOR=nvim`), then installs the tmux plugins
(TPM, tmux-resurrect, tmux-continuum). Install tmux itself on the box first; the plugin step
needs git + internet.

### 2. Herdr (config + plugins)

Needs herdr installed on the box (herdr.dev), then:

```bash
bash dev-environment-vdi/linux/setup-herdr.sh
```

Copies `linux/herdr/config.toml` into `~/.config/herdr/config.toml` (with a timestamped backup),
installs the two GitHub plugins the keybinds rely on (`smarzban/herdr-file-viewer`,
`plannotator/herdr-annotate`), runs `herdr config check`, and reloads a running server.

### 3. Agent skills (claude-code + github-copilot)

Needs Node.js 22.20+ on PATH (nvm is fine, the `.bashrc` loads it):

```bash
bash dev-environment-vdi/linux/setup-skills.sh
```

Installs the skill sets globally via the skills CLI: `mattpocock/skills` (the full set),
`poteto/noodle` (unslop), plus the two herdr skills. They land in `~/.agents/skills/` with
symlinks into `~/.claude/skills/`. Update later with `npx -y skills@latest update`.

### 4. SSH key

```bash
bash dev-environment-vdi/linux/ssh-setup.sh                 # generate a new ed25519 pair if none exists
bash dev-environment-vdi/linux/ssh-setup.sh --import FILE   # or import a private key you already have
cat some/key | bash dev-environment-vdi/linux/ssh-setup.sh --import -
```

Prints the public key for you to add to GitHub/Bitbucket. Never overwrites an existing key
(`--force` to replace). Private keys stay on the box and in your clipboard, never in this repo.

### Terminal niceties (the herdr file viewer likes these)

`git-delta` and `bat` are in the distro repos; `glow` from the charmbracelet releases
(e.g. `sudo dpkg -i glow_*.deb` on amd64). If your `bat` is `batcat` only, a
`sudo ln -sf /usr/bin/batcat /usr/local/bin/bat` fixes the name.

> This repo is public so the Windows one-liner stays passwordless. Keep it that way, and don't
> commit secrets or tokens into any file here.

## Files

- `bootstrap.ps1` — the one-liner entry point.
- `restore.ps1` — does the actual rebuilding.
- `export.ps1` — captures live VS Code config back into this repo.
- `ssh-setup.ps1` — interactive helper to set up an SSH key pair + config in `%USERPROFILE%\.ssh` (two Notepad pastes). Run as a file, don't paste the block.
- `settings.json` — VS Code user settings.
- `keybindings.json` — VS Code keybindings.
- `extensions.txt` — one extension id per line.
- `linux/.bashrc`, `linux/.tmux.conf` — Linux dotfiles, restored by `linux/restore.sh`.
- `linux/restore.sh` — Linux dotfiles + tmux plugin restore.
- `linux/herdr/config.toml` — herdr config (theme, keybinds for the two plugins), no secrets.
- `linux/setup-herdr.sh` — restores the herdr config and installs its two plugins.
- `linux/setup-skills.sh` — installs the agent skill sets for claude-code + github-copilot.
- `linux/ssh-setup.sh` — Linux SSH key pair setup (generate or import), prints the public key.

## Notes

- Everything lands under `%USERPROFILE%\dev-tools` (or `$env:DEVENV_ROOT`), so it needs no admin.
- `settings.json` and `keybindings.json` here are placeholders until you run `export.ps1` (or
  drop your real ones in). `extensions.txt` already has your full list.
