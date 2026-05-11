<p align="center">
  <img src="docs/logo.svg" alt="dirnotice" width="640"/>
</p>

<p align="center">
  <strong>Per-directory Messages of the Day for Linux terminals</strong><br/>
  Shows a project welcome notice once per shell session when you <code>cd</code> into a directory.<br/>
  Works with <strong>zsh</strong> and <strong>bash</strong>. No dependencies. Pure bash.
</p>

<p align="center">
  <a href="#install">Install</a> ·
  <a href="#usage">Usage</a> ·
  <a href="#template-gallery">Templates</a> ·
  <a href="#how-it-works">How it works</a>
</p>

---

## What it does

Drop a `.motd` bash script into any project directory. The first time you `cd` into that directory in a new terminal session, the notice fires. Subsequent `cd`s are silent. New terminal = fresh session.

```
$ cd ~/myproject

  ──── myproject ──────────────────────────────────────────────
    myproject                          branch: main
  ─────────────────────────────────────────────────────────────

    Quick start
    make dev                   # start dev server
    make test                  # run tests

    Useful links
    http://localhost:3000       # local dev server

    Edit this notice: dirnotice edit
  ─────────────────────────────────────────────────────────────
```

---

## Install

### One-liner

```bash
git clone https://github.com/danindiana/dirnotice /tmp/dirnotice
cd /tmp/dirnotice && ./install.sh
```

### System-wide (all users, needs sudo)

```bash
./install.sh --system
```

### Manual

```bash
# Copy binary somewhere in your PATH
cp dirnotice ~/.local/bin/

# Copy data files
mkdir -p ~/.local/share/dirnotice
cp -r shell templates ~/.local/share/dirnotice/

# Add shell hooks to rc files
dirnotice install

# Reload
source ~/.zshrc   # or source ~/.bashrc
```

### Tab completions

**zsh** — `install.sh` copies `completions/_dirnotice` to `~/.local/share/zsh/site-functions/`. To activate, add that path to your `fpath` before calling `compinit`:

```zsh
# in ~/.zshrc, before compinit
fpath=(~/.local/share/zsh/site-functions $fpath)
autoload -Uz compinit && compinit
```

**bash** — source the completion file:

```bash
# in ~/.bashrc
source ~/.local/share/dirnotice/completions/dirnotice.bash
# (install.sh does not add this automatically — add it manually)
```

### Migrating an existing chpwd() hook

If your `~/.zshrc` already has a hand-rolled `chpwd()` that checks for `.motd` files (common if you set this up manually), run:

```bash
dirnotice install --replace
```

This removes the old `chpwd()` and `_MOTD_SEEN` lines and writes the dirnotice sentinel block instead. Back up your `~/.zshrc` first if you have other logic inside your existing `chpwd()`.

---

## Usage

```
dirnotice <subcommand> [options]
```

| Subcommand | Description |
|-----------|-------------|
| `init` | Scaffold a `.motd` template in the current directory |
| `edit` | Open `.motd` in `$EDITOR` (fallback: nano → vi) |
| `show` | Manually display the current directory's `.motd` |
| `install` | Add shell hooks to `~/.zshrc` and `~/.bashrc` |
| `install --replace` | Replace an existing `chpwd()` in `~/.zshrc` |
| `list` | Find all `.motd` files under the current directory tree |
| `version` | Print version |

### Quick start for a new project

```bash
cd ~/myproject
dirnotice init       # creates .motd from template
dirnotice edit       # customize it
echo '.motd' >> .gitignore   # keep it local — it's machine-specific
```

---

## Template gallery

The default template (`dirnotice init`) looks like this:

```bash
#!/usr/bin/env bash
C='\e[36m'; Y='\e[33m'; M='\e[35m'; G='\e[32m'
W='\e[97m'; D='\e[2m';  R='\e[0m';  B='\e[1m'

HR="${C}$(printf '─%.0s' $(seq 1 62))${R}"

echo -e ""
echo -e "$HR"
echo -e "  ${B}${C}$(basename "$PWD")${R}"
echo -e "  ${D}branch: $(git branch --show-current 2>/dev/null || echo 'not a git repo')${R}"
echo -e "$HR"
echo -e ""
echo -e "  ${W}Quick start${R}"
echo -e "  ${Y}make dev${R}                   ${D}# start dev server${R}"
echo -e "  ${Y}make test${R}                  ${D}# run tests${R}"
echo -e ""
echo -e "  ${M}Useful links${R}"
echo -e "  ${M}http://localhost:3000${R}      ${D}# local dev server${R}"
echo -e ""
echo -e "  ${D}Edit this notice: dirnotice edit${R}"
echo -e "$HR"
echo -e ""
```

### ANSI color reference

| Variable | Code | Color |
|----------|------|-------|
| `C` | `\e[36m` | Cyan (headers) |
| `Y` | `\e[33m` | Yellow (commands) |
| `M` | `\e[35m` | Magenta (URLs / GPU) |
| `G` | `\e[32m` | Green (output paths) |
| `W` | `\e[97m` | Bright white (section labels) |
| `D` | `\e[2m`  | Dim (comments) |
| `R` | `\e[0m`  | Reset |
| `B` | `\e[1m`  | Bold |

---

## How it works

### zsh

```zsh
typeset -gA _DIRNOTICE_SEEN

function chpwd() {
    if [[ -f "${PWD}/.motd" && -z "${_DIRNOTICE_SEEN[$PWD]}" ]]; then
        _DIRNOTICE_SEEN[$PWD]=1
        bash "${PWD}/.motd"
    fi
}
```

`chpwd()` fires after every `cd`. `_DIRNOTICE_SEEN` is a global associative array (keyed by absolute path) that persists for the shell session. New terminal = new array = notices fire again.

### bash

Bash has no `chpwd()`. The hook uses `PROMPT_COMMAND` with a `$PWD` change detector:

```bash
_dirnotice_check() {
    if [[ "$PWD" != "$_DIRNOTICE_PREV_PWD" ]]; then
        _DIRNOTICE_PREV_PWD="$PWD"
        if [[ -f "${PWD}/.motd" && ":${_DIRNOTICE_SEEN}:" != *":${PWD}:"* ]]; then
            _DIRNOTICE_SEEN="${_DIRNOTICE_SEEN}:${PWD}"
            bash "${PWD}/.motd"
        fi
    fi
}
PROMPT_COMMAND="_dirnotice_check; ${PROMPT_COMMAND}"
```

### Session semantics

- **One terminal = one session.** Open two terminals in the same directory: the notice fires in each. That's correct.
- **Nested projects.** `cd myproject/subdir` with its own `.motd` fires independently. Both are tracked separately.
- **`.motd` runs in a subprocess** (`bash .motd`, not `source`). It cannot pollute your interactive shell's environment, and any `exit` inside it is contained.

---

## gitignore

`.motd` files are machine-specific (they contain local paths, project-specific commands, and sometimes machine hostnames). Add them to `.gitignore`:

```
.motd
```

`dirnotice init` reminds you of this after scaffolding.

---

## Troubleshooting

**Notice doesn't fire on `cd`**
- Confirm the hook is active: `grep -n dirnotice ~/.zshrc` should show the sentinel block.
- Reload your shell: `source ~/.zshrc`.
- Confirm `.motd` exists and is executable: `ls -la .motd`.
- Test manually: `dirnotice show`.

**Notice fires every time (not once per session)**
- You may have both the old `_MOTD_SEEN` hook and the new dirnotice hook active simultaneously. Run `dirnotice install --replace` to consolidate.

**ANSI color codes show as literal text (e.g. `\e[36m`)**
- Your `.motd` must use `echo -e` (not plain `echo`) or `printf`. The default template already does this.
- VSCode terminal: set `"terminal.integrated.env.linux": {"TERM": "xterm-256color"}` if colors look wrong.

**`dirnotice: command not found` after install**
- `~/.local/bin` is not in your `$PATH`. Add to `~/.zshrc` or `~/.bashrc`:
  ```bash
  export PATH="${HOME}/.local/bin:${PATH}"
  ```

**bash: notice doesn't fire at shell startup (only after first `cd`)**
- This is by design for bash (PROMPT_COMMAND fires before each prompt, not at startup). Open a new shell inside the target directory and the first prompt will trigger it. For zsh, the hook fires at startup too.

---

## Uninstall

```bash
cd /path/to/dirnotice-repo
./uninstall.sh
```

Or just remove the hooks without touching the binary:

```bash
dirnotice uninstall
```

`uninstall.sh` additionally removes the binary and `~/.local/share/dirnotice/`.

---

## License

MIT — see [LICENSE](LICENSE).
