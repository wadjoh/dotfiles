#!/bin/sh
set -eu
command -v pacman >/dev/null || exit 0

if ! systemctl is-active -q sshd; then
  sudo ufw allow ssh
  sudo ufw enable
  sudo systemctl enable --now sshd
fi

systemctl is-active -q docker || sudo systemctl enable --now docker

# Takes effect after the next login.
id -nG "$(id -un)" | grep -qw docker || sudo usermod -aG docker "$(id -un)"
