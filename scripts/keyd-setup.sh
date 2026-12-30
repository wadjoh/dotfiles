#!/bin/sh
# Opt-in: remap keys so CachyOS behaves like macOS. Run it by hand.
set -eu
sudo pacman -S --needed keyd
sudo install -Dm644 "$(dirname "$0")/keyd.conf" /etc/keyd/default.conf
sudo systemctl enable --now keyd
sudo keyd reload
