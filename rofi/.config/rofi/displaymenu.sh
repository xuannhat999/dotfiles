#!/bin/bash

LAPTOP="eDP-1"
LAPTOP_W=1920 # chiều rộng màn laptop, dùng để xếp vị trí màn ngoài

# Lấy danh sách màn hình ngoài đang cắm (bỏ eDP-*)
mapfile -t EXTS < <(wlr-randr | awk '/^[^[:space:]]/ {print $1}' | grep -v '^eDP-')

if [ "${#EXTS[@]}" -eq 0 ]; then
  notify-send "Màn hình" "Không tìm thấy màn hình ngoài nào đang kết nối"
  exit 1
fi

EXT_LIST="${EXTS[*]}"

cleanup_mirror() { pkill -x wl-mirror 2>/dev/null; }
on() { wlr-randr --output "$1" --on; }
off() { wlr-randr --output "$1" --off; }
# place <output> <x>: bật màn và đặt vị trí
place() { wlr-randr --output "$1" --on --pos "$2,0"; }

# Mirror laptop sang màn đích (fullscreen trên màn đích)
start_mirror() {
  setsid wl-mirror --fullscreen --fullscreen-output "$1" "$LAPTOP" >/dev/null 2>&1 &
}

CHOICE=$(printf "1. Mirror (Laptop -> %s)\n2. Extend (Laptop + %s)\n3. Only Self\n4. Only Connecting Monitor (%s)" \
  "$EXT_LIST" "$EXT_LIST" "$EXT_LIST" | rofi -dmenu -i -p "Màn hình")

[ -z "$CHOICE" ] && exit 0

case "$CHOICE" in
1.*) # Mirror: màn ngoài là bản sao của laptop
  cleanup_mirror
  on "$LAPTOP"
  for e in "${EXTS[@]}"; do on "$e"; done
  sleep 0.5
  for e in "${EXTS[@]}"; do start_mirror "$e"; done
  ;;
2.*) # Extend: mỗi màn là một không gian riêng, xếp từ trái sang phải
  cleanup_mirror
  place "$LAPTOP" 0
  x=$LAPTOP_W
  for e in "${EXTS[@]}"; do
    place "$e" "$x"
    x=$((x + LAPTOP_W))
  done
  ;;
3.*) # Only Self: chỉ dùng laptop
  cleanup_mirror
  place "$LAPTOP" 0
  for e in "${EXTS[@]}"; do off "$e"; done
  ;;
4.*) # Only Connecting Monitor: chỉ dùng màn ngoài, tắt laptop
  cleanup_mirror
  x=0
  for e in "${EXTS[@]}"; do
    place "$e" "$x"
    x=$((x + LAPTOP_W))
  done
  off "$LAPTOP"
  ;;
esac
