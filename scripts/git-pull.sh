#!/usr/bin/env bash

source "${HOME}/.dotfiles/lib/config.sh"

# While I am happy to share my dotfiles with the world, I keep
# a few sensitive items within another private repository.
if [ -e "${FOUNDRY}" ]; then
    info "Pulling latest from Git: ${FOUNDRY}"
    cd "${FOUNDRY}" || abort "Could not enter ${FOUNDRY}"
    git pull
    printf "\n"
fi

info "Pulling latest from Git: ${DOTFILES}"
cd "${DOTFILES}" || abort "Could not enter ${DOTFILES}"
git pull
printf "\n"
