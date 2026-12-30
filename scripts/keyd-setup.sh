#!/bin/sh
set -eu
sudo pacman -S --needed keyd
sudo install -Dm644 "$(dirname "$0")/keyd.conf" /etc/keyd/default.conf
sudo systemctl enable keyd
sudo systemctl restart keyd
