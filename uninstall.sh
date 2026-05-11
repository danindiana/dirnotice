#!/usr/bin/env bash
# dirnotice uninstaller
set -euo pipefail

C='\e[36m'; G='\e[32m'; Y='\e[33m'; R='\e[0m'; B='\e[1m'; D='\e[2m'
_ok()   { echo -e "  ${G}✓${R} $*"; }
_warn() { echo -e "  ${Y}⚠${R}  $*"; }
_section() { echo -e "\n  ${B}${C}$*${R}"; echo -e "  ${C}$(printf '─%.0s' $(seq 1 48))${R}"; }

SYSTEM=0
for arg in "$@"; do
    [[ "$arg" == "--system" ]] && SYSTEM=1
done

BIN_DIR="${HOME}/.local/bin"
DATA_DIR="${HOME}/.local/share/dirnotice"
[[ "$SYSTEM" -eq 1 ]] && BIN_DIR="/usr/local/bin" && DATA_DIR="/usr/local/share/dirnotice"

_section "dirnotice uninstaller"

# ── remove sentinel blocks from rc files ──────────────────────────────────────
_section "Removing shell hooks"
for rc in "${HOME}/.zshrc" "${HOME}/.bashrc"; do
    [[ -f "$rc" ]] || continue
    if grep -q "# dirnotice-start" "$rc" 2>/dev/null; then
        sed -i '/# dirnotice-start/,/# dirnotice-end/d' "$rc"
        _ok "Removed dirnotice block from $rc"
    else
        _warn "No dirnotice block found in $rc"
    fi
done

# ── remove binary ─────────────────────────────────────────────────────────────
_section "Removing binary"
if [[ -f "${BIN_DIR}/dirnotice" ]]; then
    if [[ "$SYSTEM" -eq 1 ]]; then
        sudo rm "${BIN_DIR}/dirnotice"
    else
        rm "${BIN_DIR}/dirnotice"
    fi
    _ok "Removed ${BIN_DIR}/dirnotice"
else
    _warn "${BIN_DIR}/dirnotice not found"
fi

# ── remove data dir ───────────────────────────────────────────────────────────
_section "Removing data files"
if [[ -d "$DATA_DIR" ]]; then
    if [[ "$SYSTEM" -eq 1 ]]; then
        sudo rm -rf "$DATA_DIR"
    else
        rm -rf "$DATA_DIR"
    fi
    _ok "Removed $DATA_DIR"
else
    _warn "$DATA_DIR not found"
fi

echo ""
_ok "dirnotice uninstalled. Reload your shell to deactivate the hooks."
echo ""
