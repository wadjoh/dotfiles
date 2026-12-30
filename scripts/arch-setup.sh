#!/bin/sh
# Server services and groups. Runs after `mise bootstrap` and does nothing when already set up.
set -eu
command -v pacman >/dev/null || exit 0

if ! systemctl is-active -q sshd; then
  sudo ufw allow ssh
  sudo ufw enable
  sudo systemctl enable --now sshd
fi

systemctl is-active -q docker || sudo systemctl enable --now docker

# Takes effect after the next login.
id -nG | grep -qw docker || sudo usermod -aG docker "$(id -un)"
