#!/usr/bin/env bash
# dirnotice installer
# Usage: ./install.sh [--system]
set -euo pipefail

VERSION="0.1.0"
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

C='\e[36m'; G='\e[32m'; Y='\e[33m'; R='\e[0m'; B='\e[1m'; D='\e[2m'; ERR='\e[31m'
_info()    { echo -e "  ${C}→${R} $*"; }
_ok()      { echo -e "  ${G}✓${R} $*"; }
_warn()    { echo -e "  ${Y}⚠${R}  $*"; }
_err()     { echo -e "  ${ERR}✗${R} $*" >&2; }
_section() { echo -e "\n  ${B}${C}$*${R}"; echo -e "  ${C}$(printf '─%.0s' $(seq 1 48))${R}"; }

SYSTEM=0
for arg in "$@"; do
    case "$arg" in
        --system) SYSTEM=1 ;;
        --help|-h)
            echo "Usage: ./install.sh [--system]"
            echo "  (default) Install to ~/.local/bin — no sudo needed"
            echo "  --system  Install to /usr/local/bin — requires sudo"
            exit 0
            ;;
        *) _err "Unknown option: $arg"; exit 1 ;;
    esac
done

if [[ "$SYSTEM" -eq 1 ]]; then
    BIN_DIR="/usr/local/bin"
    DATA_DIR="/usr/local/share/dirnotice"
    INSTALL_CMD="sudo"
else
    BIN_DIR="${HOME}/.local/bin"
    DATA_DIR="${HOME}/.local/share/dirnotice"
    INSTALL_CMD=""
fi

_section "dirnotice v${VERSION} installer"
echo ""
_info "Install target: ${BIN_DIR}/dirnotice"
_info "Data directory: ${DATA_DIR}"
echo ""

# ── binary ────────────────────────────────────────────────────────────────────
_section "Installing binary"
mkdir -p "$BIN_DIR"
if [[ -n "$INSTALL_CMD" ]]; then
    sudo install -m 755 "${REPO_DIR}/dirnotice" "${BIN_DIR}/dirnotice"
else
    install -m 755 "${REPO_DIR}/dirnotice" "${BIN_DIR}/dirnotice"
fi
_ok "dirnotice → ${BIN_DIR}/dirnotice"

# ── data files ────────────────────────────────────────────────────────────────
_section "Installing data files"
if [[ -n "$INSTALL_CMD" ]]; then
    sudo mkdir -p "${DATA_DIR}/shell" "${DATA_DIR}/templates"
    sudo cp "${REPO_DIR}/shell/dirnotice.zsh"  "${DATA_DIR}/shell/"
    sudo cp "${REPO_DIR}/shell/dirnotice.bash" "${DATA_DIR}/shell/"
    sudo cp "${REPO_DIR}/templates/default.motd" "${DATA_DIR}/templates/"
else
    mkdir -p "${DATA_DIR}/shell" "${DATA_DIR}/templates"
    cp "${REPO_DIR}/shell/dirnotice.zsh"  "${DATA_DIR}/shell/"
    cp "${REPO_DIR}/shell/dirnotice.bash" "${DATA_DIR}/shell/"
    cp "${REPO_DIR}/templates/default.motd" "${DATA_DIR}/templates/"
fi
_ok "shell hooks → ${DATA_DIR}/shell/"
_ok "templates   → ${DATA_DIR}/templates/"

# ── completions ───────────────────────────────────────────────────────────────
if [[ -d "${REPO_DIR}/completions" ]]; then
    _section "Installing completions"
    ZSH_COMP_DIR="${HOME}/.local/share/zsh/site-functions"
    mkdir -p "$ZSH_COMP_DIR"
    cp "${REPO_DIR}/completions/_dirnotice" "${ZSH_COMP_DIR}/_dirnotice" 2>/dev/null || true
    _ok "zsh completion → ${ZSH_COMP_DIR}/_dirnotice"
fi

# ── shell hooks ───────────────────────────────────────────────────────────────
_section "Adding shell hooks"
"${BIN_DIR}/dirnotice" install

# ── PATH check ────────────────────────────────────────────────────────────────
if [[ "$SYSTEM" -eq 0 ]] && [[ ":${PATH}:" != *":${BIN_DIR}:"* ]]; then
    echo ""
    _warn "${BIN_DIR} is not in your \$PATH."
    echo -e "  Add this to your shell rc file:"
    echo -e "    ${D}export PATH=\"\${HOME}/.local/bin:\${PATH}\"${R}"
fi

# ── done ──────────────────────────────────────────────────────────────────────
echo ""
_section "Done"
echo ""
_ok "dirnotice ${VERSION} installed"
echo ""
echo -e "  ${D}Reload your shell:  source ~/.zshrc  or  source ~/.bashrc${R}"
echo -e "  ${D}Quick test:         mkdir /tmp/dn-test && cd /tmp/dn-test && dirnotice init && cd /tmp && cd /tmp/dn-test${R}"
echo ""
