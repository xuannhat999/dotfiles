#!/usr/bin/env bash
set -euo pipefail

dir="$HOME/Pictures/Screenshots"

mkdir -p "$dir"
geometry=$(slurp -d) || exit 0
[ -n "$geometry" ] || exit 0

file="$dir/$(date +%Y-%m-%d_%H-%M-%S).png"
grim -g "$geometry" "$file"
wl-copy < "$file"
notify-send "Region captured & copied !"
