# dirnotice — zsh hook
# Sourced by ~/.zshrc via `dirnotice install`
# Shows .motd once per shell session when cd-ing into a directory.

typeset -gA _DIRNOTICE_SEEN

function chpwd() {
    if [[ -f "${PWD}/.motd" && -z "${_DIRNOTICE_SEEN[$PWD]}" ]]; then
        _DIRNOTICE_SEEN[$PWD]=1
        bash "${PWD}/.motd"
    fi
}

# Fire once at shell startup for the initial directory
if [[ -f "${PWD}/.motd" && -z "${_DIRNOTICE_SEEN[$PWD]}" ]]; then
    _DIRNOTICE_SEEN[$PWD]=1
    bash "${PWD}/.motd"
fi
