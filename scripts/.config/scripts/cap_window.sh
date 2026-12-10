#!/usr/bin/env bash
set -euo pipefail

dir="$HOME/Pictures/Screenshots"
geometry=$(mmsg get focusing-client | jq -r '"\(.x),\(.y) \(.width)x\(.height)"')

if [ -z "$geometry" ] || [ "$geometry" = "null" ]; then
  exit 1
fi

mkdir -p "$dir"
file="$dir/$(date +%Y%m%d%H%M%S).png"
grim -g "$geometry" "$file"
wl-copy < "$file"
notify-send "Window captured & copied !"
