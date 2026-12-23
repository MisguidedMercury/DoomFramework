#!/usr/bin/env bash

# Define functions
print_error() {
  cat <<"EOF"
Usage: ./volumecontrol.sh -[device] <actions>
...valid devices are...
    i   -- input device
    o   -- output device
    p   -- player application
...valid actions are...
    i   -- increase volume [+2]
    d   -- decrease volume [-2]
    m   -- mute [x]
EOF
  exit 1
}

icon() {
  local target_kind="$1"
  local target="$2"
  vol=$(pactl "get-${target_kind}-volume" "$target" | awk '{print $5}' | sed 's/%//')
  mute=$(pactl "get-${target_kind}-mute" "$target" | awk '{print $2}')

  if [ "$mute" = "yes" ] || [ "$vol" -eq 0 ]; then
    icon="volume-level-muted"
  elif [ "$vol" -lt 33 ]; then
    icon="volume-level-low"
  elif [ "$vol" -lt 66 ]; then
    icon="volume-level-medium"
  else
    icon="volume-level-high"
  fi
}

send_notification() {
  local target_kind="$1"
  local target="$2"
  icon "$target_kind" "$target"
  notify-send -a "state" -r 91190 -i "$icon" -h int:value:"$vol" "Volume: ${vol}%" -u low
}

notify_mute() {
  local target_kind="$1"
  local target="$2"
  mute=$(pactl "get-${target_kind}-mute" "$target" | awk '{print $2}')
  if [ "$mute" = "yes" ]; then
    notify-send -a "state" -r 91190 -i "volume-level-muted" "Volume: Muted" -u low
  else
    icon "$target_kind" "$target"
    notify-send -a "state" -r 91190 -i "$icon" "Volume: Unmuted" -u low
  fi
}

action_volume() {
  local action="$1"
  local target_kind="$2"
  local target="$3"
  case "$action" in
  i)
    current_vol=$(pactl "get-${target_kind}-volume" "$target" | awk '{print $5}' | sed 's/%//')
    if [ "$current_vol" -lt 100 ]; then
      new_vol=$((current_vol + 2))
      [ "$new_vol" -gt 100 ] && new_vol=100
      pactl "set-${target_kind}-volume" "$target" "${new_vol}%"
    fi
    ;;
  d)
    current_vol=$(pactl "get-${target_kind}-volume" "$target" | awk '{print $5}' | sed 's/%//')
    new_vol=$((current_vol - 2))
    [ "$new_vol" -lt 0 ] && new_vol=0
    pactl "set-${target_kind}-volume" "$target" "${new_vol}%"
    ;;
  esac
}

select_output() {
  if [ $# -gt 0 ]; then
    desc="$*"
    device=$(pactl list sinks | grep -C2 -F "Description: $desc" | grep Name | cut -d: -f2 | xargs)
    if pactl set-default-sink "$device"; then
      notify-send -r 91190 "Activated: $desc"
    else
      notify-send -r 91190 "Error activating $desc"
    fi
  else
    pactl list sinks | grep -ie "Description:" | awk -F ': ' '{print $2}' | sort
  fi
}

target_kind="sink"
target="@DEFAULT_SINK@"

# Evaluate device option
while getopts iop:s DeviceOpt; do
  case "${DeviceOpt}" in
  i)
    nsink=$(pactl list sources short | awk '{print $2}')
    [ -z "${nsink}" ] && echo "ERROR: Input device not found..." && exit 0
    target_kind="source"
    target="@DEFAULT_SOURCE@"
    ;;
  o)
    nsink=$(pactl list sinks short | awk '{print $2}')
    [ -z "${nsink}" ] && echo "ERROR: Output device not found..." && exit 0
    target_kind="sink"
    target="@DEFAULT_SINK@"
    ;;
  p)
    nsink=$(playerctl --list-all | grep -w "${OPTARG}")
    [ -z "${nsink}" ] && echo "ERROR: Player ${OPTARG} not active..." && exit 0
    player="$nsink"
    ;;
  s)
    # Select an output device
    shift $((OPTIND - 1))
    select_output "$@"
    exit
    ;;
  *) print_error ;;
  esac
done

# Set default variables
shift $((OPTIND - 1))

# Execute action
if [ -n "${player:-}" ]; then
  case "${1:-}" in
  i) playerctl -p "$player" volume 0.02+ ;;
  d) playerctl -p "$player" volume 0.02- ;;
  m) playerctl -p "$player" play-pause ;;
  *) print_error ;;
  esac
  exit 0
fi

case "${1:-}" in
i) action_volume i "$target_kind" "$target" ;;
d) action_volume d "$target_kind" "$target" ;;
m) pactl "set-${target_kind}-mute" "$target" toggle && notify_mute "$target_kind" "$target" && exit 0 ;;
*) print_error ;;
esac

send_notification "$target_kind" "$target"
