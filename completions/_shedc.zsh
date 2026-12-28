#compdef shedc

_shedc_services() {
    local sessbase=""
    local conf_dir fallback_dir svc_dir
    local -a services

    if [[ -n "$SHED_SESSION" && "$SHED_SESSION" != "default" ]]; then
        sessbase="/${SHED_SESSION}"
    fi

    conf_dir="${XDG_CONFIG_HOME:-${HOME}/.config}/shed${sessbase}"
    if [[ -d "${XDG_CONFIG_HOME:-${HOME}/.config}/shed/conf" ]]; then
        conf_dir="${XDG_CONFIG_HOME:-${HOME}/.config}/shed/conf"
    fi
    fallback_dir="/etc/shed${sessbase}"

    if [[ -d "${conf_dir}/services" ]] && [[ -n "$(ls -A "${conf_dir}/services" 2>/dev/null)" ]]; then
        svc_dir="${conf_dir}/services"
    elif [[ -d "${fallback_dir}/services" ]] && [[ -n "$(ls -A "${fallback_dir}/services" 2>/dev/null)" ]]; then
        svc_dir="${fallback_dir}/services"
    else
        return 0
    fi

    for f in "${svc_dir}"/*(N.); do
        services+=("${f:t}")
    done

    _describe -t services 'session service' services
}

_shedc() {
    local context state state_descr line
    typeset -A opt_args

    local -a subcommands
    subcommands=(
        'hup:send HUP signal to session service(s)'
        'stop:send TERM signal to session service(s)'
        'start:request shed daemon to start session service(s)'
        'restart:stop and start session service(s)'
        'status:show status of session service(s) and components'
        'logout:stop all services/components and terminate session'
        'reload:re-exec shed daemon in-place'
        'relaunch:stop all services and reload shed daemon'
        'info:show running shed daemon metadata'
    )

    _arguments -C \
        '-h[show help information]' \
        '-n[dry run without executing actions]' \
        '-p[pretty print daemon reply and status]' \
        '-V[show shedc version]' \
        '1:action:->cmds' \
        '2:target:->args' && return 0

    case "$state" in
        cmds)
            _describe -t commands 'shedc action' subcommands
            ;;
        args)
            case "$line[1]" in
                hup|stop|start|restart|status)
                    _alternative \
                        'all:target:(all)' \
                        'services:session service:_shedc_services'
                    ;;
            esac
            ;;
    esac
}

_shedc "$@"
