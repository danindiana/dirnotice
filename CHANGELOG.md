# Changelog

## [0.1.0] — 2026-05-10

### Added
- `dirnotice init` — scaffold `.motd` template with ANSI color variables
- `dirnotice edit` — open `.motd` in `$EDITOR`
- `dirnotice show` — manually fire the current directory's `.motd`
- `dirnotice install` — add shell hooks to `~/.zshrc` and `~/.bashrc` via sentinel blocks
- `dirnotice install --replace` — migrate an existing `chpwd()` hook to dirnotice
- `dirnotice uninstall` — remove sentinel blocks from rc files
- `dirnotice list` — find all `.motd` files under the current tree
- `dirnotice version`
- `shell/dirnotice.zsh` — zsh hook using `chpwd()` + `typeset -gA _DIRNOTICE_SEEN`
- `shell/dirnotice.bash` — bash hook using `PROMPT_COMMAND` + PWD-change detector
- `install.sh` / `uninstall.sh` — full installer and clean removal
- zsh and bash tab completions
- Graphviz terminal-mockup logo (`docs/logo.svg`)
