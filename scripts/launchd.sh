#!/usr/bin/env bash

source "${HOME}/.dotfiles/lib/config.sh"

# Render each plist template in config/launchd into ~/Library/LaunchAgents,
# replacing __HOME__ with the current home directory. An agent is reloaded
# only when its rendered plist differs from the installed copy.

TEMPLATES="${DOTFILES}/config/launchd"
AGENTS="${HOME}/Library/LaunchAgents"
DOMAIN="gui/$(id -u)"

info "Installing launchd agents."
mkdir -p "${AGENTS}" "${HOME}/Library/Logs"

for template in "${TEMPLATES}"/*.plist; do
    [ -e "${template}" ] || continue

    name=$(basename "${template}")
    label="${name%.plist}"
    target="${AGENTS}/${name}"
    rendered=$(sed "s|__HOME__|${HOME}|g" "${template}")

    if [ -f "${target}" ] && [ "${rendered}" == "$(cat "${target}")" ]; then
        line "${label} - already installed"
        continue
    fi

    first_install=false
    [ -f "${target}" ] || first_install=true

    launchctl bootout "${DOMAIN}/${label}" 2>/dev/null
    printf '%s\n' "${rendered}" > "${target}"

    if launchctl bootstrap "${DOMAIN}" "${target}"; then
        success "${label} - loaded"
    else
        warn "${label} - failed to load"
        continue
    fi

    if [ "${first_install}" = true ]; then
        warn "launchd runs these agents with /bin/zsh, which needs permission to read your folders."
        warn "If ~/Library/Logs/${label#com.dascentral.}.log shows \"Operation not permitted\", add /bin/zsh under"
        warn "System Settings > Privacy & Security > Full Disk Access, then run:"
        warn "  launchctl kickstart -k ${DOMAIN}/${label}"
    fi
done
printf "\n"
