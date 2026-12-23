# Shortcuts shared by every window manager. Moving between windows and
# workspaces is set in home/desktop/wms/<name>.nix, because each one does it differently.
{apps}: let
  bind = mods: key: description: command: {inherit mods key description command;};
  mod = bind ["Mod"];
  shift = bind ["Mod" "Shift"];
  ctrl = bind ["Mod" "Ctrl"];
  alt = bind ["Mod" "Alt"];
  plain = bind [];
in [
  # Apps
  (mod "Return" "Terminal" apps.terminal)
  (mod "W" "Web browser" apps.browser)
  (mod "T" "File manager" apps.fileManager)
  (mod "N" "Editor" apps.editor)

  # Menus
  (mod "D" "App launcher" "doom-shell launcher")
  (shift "Return" "App launcher" "doom-shell launcher")
  (mod "V" "Clipboard history" "doom-shell clipboard")
  (shift "V" "Clipboard history (cliphist)" "doom-clipboard")
  (mod "E" "Emoji" "rofimoji --action copy")
  (alt "W" "Search the web" "web-search")
  (mod "Tab" "Overview of all windows" "doom-shell overview")
  (mod "F1" "Shortcut list" "qs-keybinds")
  (ctrl "C" "Cheatsheets" "qs-cheatsheets")

  # Bar and session
  (mod "C" "Control center" "doom-shell control-center")
  (mod "M" "Notifications" "doom-shell notifications")
  (shift "W" "Choose a wallpaper" "doom-shell wallpaper")
  (alt "P" "Bar settings" "doom-shell settings")
  (alt "B" "Switch between Noctalia and Waybar" "doom-shell switch")
  (mod "X" "Power menu" "doom-shell power")
  (ctrl "L" "Lock" "doom-shell lock")
  (shift "C" "Log out" "doom-shell logout")

  # Screenshots
  (mod "S" "Screenshot of an area" "doom-shell screenshot")
  (ctrl "S" "Screenshot of everything" "doom-shell screenshot-full")
  (alt "C" "Pick a color" "hyprpicker -a")

  # Sound, music and brightness keys
  (plain "XF86AudioRaiseVolume" "Volume up" "doom-shell volume-up")
  (plain "XF86AudioLowerVolume" "Volume down" "doom-shell volume-down")
  (plain "XF86AudioMute" "Mute" "doom-shell mute")
  (plain "XF86AudioMicMute" "Mute the microphone" "doom-shell mic-mute")
  (plain "XF86AudioPlay" "Play or pause" "playerctl play-pause")
  (plain "XF86AudioNext" "Next track" "playerctl next")
  (plain "XF86AudioPrev" "Previous track" "playerctl previous")
  (plain "XF86MonBrightnessUp" "Brighter" "doom-shell brightness-up")
  (plain "XF86MonBrightnessDown" "Darker" "doom-shell brightness-down")
]
