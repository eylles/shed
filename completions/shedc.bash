# bash completion for shedc

_shedc_services() {
    local sessbase=""
    local conf_dir fallback_dir svc_dir
    local f name

    if [ -n "$SHED_SESSION" ] && [ "$SHED_SESSION" != "default" ]; then
        sessbase="/${SHED_SESSION}"
    fi

    conf_dir="${XDG_CONFIG_HOME:-${HOME}/.config}/shed${sessbase}"
    if [ -d "${XDG_CONFIG_HOME:-${HOME}/.config}/shed/conf" ]; then
        conf_dir="${XDG_CONFIG_HOME:-${HOME}/.config}/shed/conf"
    fi
    fallback_dir="/etc/shed${sessbase}"

    if [ -d "${conf_dir}/services" ] && [ -n "$(ls -A "${conf_dir}/services" 2>/dev/null)" ]; then
        svc_dir="${conf_dir}/services"
    elif [ -d "${fallback_dir}/services" ] && [ -n "$(ls -A "${fallback_dir}/services" 2>/dev/null)" ]; then
        svc_dir="${fallback_dir}/services"
    else
        return
    fi

    for f in "${svc_dir}"/*; do
        [ -f "$f" ] || continue
        name="${f##*/}"
        printf '%s\n' "$name"
    done
}

_shedc() {
    local cur prev words cword
    cur="${COMP_WORDS[COMP_CWORD]}"
    prev="${COMP_WORDS[COMP_CWORD-1]}"

    local opts="-h -n -p -V"
    local cmds="hup stop start restart status logout reload relaunch info"
    local svc_cmds="hup stop start restart status"

    local cmd=""
    local i
    for ((i = 1; i < COMP_CWORD; i++)); do
        case "${COMP_WORDS[i]}" in
            -*) continue ;;
            *)
                cmd="${COMP_WORDS[i]}"
                break
                ;;
        esac
    done

    # Complete options if current word starts with -
    if [[ "$cur" == -* ]] && [ -z "$cmd" ]; then
        COMPREPLY=($(compgen -W "$opts" -- "$cur"))
        return 0
    fi

    # Complete primary action if none chosen yet
    if [ -z "$cmd" ]; then
        COMPREPLY=($(compgen -W "$cmds" -- "$cur"))
        return 0
    fi

    # Complete service name or 'all' for service-targeted commands
    case "$cmd" in
        hup|stop|start|restart|status)
            if [ "$prev" = "$cmd" ]; then
                local services
                services="$(_shedc_services)"
                COMPREPLY=($(compgen -W "all ${services}" -- "$cur"))
                return 0
            fi
            ;;
    esac

    return 0
}

complete -F _shedc shedc
