#!/usr/bin/env bash

# Use a dedicated narrow dark theme for the power menu if present
config="${XDG_CONFIG_HOME:-$HOME/.config}/rofi/power-menu.rasi"
rofi_args=(-dmenu -i -p "Power Menu")
[ -f "$config" ] && rofi_args+=(-config "$config")

actions=$(printf "  Lock\n  Shutdown\n  Reboot\n  Suspend\n  Hibernate\n󰞘  Logout")

# Display logout menu
selected_option=$(printf "%s\n" "$actions" | rofi "${rofi_args[@]}" || pkill -x rofi)

# Perform actions based on the selected option
case "$selected_option" in
*Lock)
  loginctl lock-session
  ;;
*Shutdown)
  systemctl poweroff
  ;;
*Reboot)
  systemctl reboot
  ;;
*Suspend)
  systemctl suspend
  ;;
*Hibernate)
  systemctl hibernate
  ;;
*Logout)
  loginctl terminate-session "$XDG_SESSION_ID"
  ;;
esac
