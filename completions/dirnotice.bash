#!/usr/bin/env bash
# dirnotice bash completion
# Source this file or place in /etc/bash_completion.d/

_dirnotice_completion() {
    local cur prev words
    COMPREPLY=()
    cur="${COMP_WORDS[COMP_CWORD]}"
    prev="${COMP_WORDS[COMP_CWORD-1]}"

    local subcommands="init edit show install list version help"

    if [[ "$prev" == "install" ]]; then
        COMPREPLY=( $(compgen -W "--replace" -- "$cur") )
        return 0
    fi

    if [[ "$COMP_CWORD" -eq 1 ]]; then
        COMPREPLY=( $(compgen -W "$subcommands" -- "$cur") )
        return 0
    fi
}

complete -F _dirnotice_completion dirnotice
