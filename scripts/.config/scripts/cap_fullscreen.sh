#!/usr/bin/env bash
set -euo pipefail

dir="$HOME/Pictures/Screenshots"
file="$dir/$(date +%Y-%m-%d_%H-%M-%S).png"

mkdir -p "$dir"
grim -c "$file"
wl-copy < "$file"
notify-send "Screen captured & copied !"
