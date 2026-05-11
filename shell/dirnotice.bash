# dirnotice — bash hook
# Sourced by ~/.bashrc via `dirnotice install`
# Shows .motd once per shell session when cd-ing into a directory.
# Uses PROMPT_COMMAND + PWD-change detection (bash has no chpwd equivalent).

_DIRNOTICE_PREV_PWD=""
_DIRNOTICE_SEEN=""

_dirnotice_check() {
    if [[ "$PWD" != "$_DIRNOTICE_PREV_PWD" ]]; then
        _DIRNOTICE_PREV_PWD="$PWD"
        if [[ -f "${PWD}/.motd" && ":${_DIRNOTICE_SEEN}:" != *":${PWD}:"* ]]; then
            _DIRNOTICE_SEEN="${_DIRNOTICE_SEEN}:${PWD}"
            bash "${PWD}/.motd"
        fi
    fi
}

# Prepend to PROMPT_COMMAND, preserving any existing value
if [[ -z "${PROMPT_COMMAND:-}" ]]; then
    PROMPT_COMMAND="_dirnotice_check"
else
    PROMPT_COMMAND="_dirnotice_check; ${PROMPT_COMMAND}"
fi
