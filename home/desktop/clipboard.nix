# Clipboard history that works in every desktop. Noctalia also has its own (Mod+V).
{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.doom.home.desktop.clipboard;

  watch = pkgs.writeShellApplication {
    name = "doom-clipboard-watch";
    runtimeInputs = with pkgs; [cliphist clipnotify findutils wl-clipboard xclip];
    text = ''
      # Wayland: two watchers, one for text and one for pictures.
      if [ -n "''${WAYLAND_DISPLAY:-}" ]; then
        wl-paste --type text --watch cliphist store &
        wl-paste --type image --watch cliphist store &
        wait -n || true
        jobs -p | xargs -r kill 2>/dev/null || true
      fi

      # X11 desktops, and Wayland desktops that do not let programs watch the clipboard (GNOME).
      if [ -n "''${DISPLAY:-}" ]; then
        while clipnotify -s clipboard; do
          xclip -o -selection clipboard 2>/dev/null | cliphist store || true
        done
      fi
      exit 1
    '';
  };

  pick = pkgs.writeShellApplication {
    name = "doom-clipboard";
    runtimeInputs = with pkgs; [cliphist config.programs.rofi.finalPackage wl-clipboard xclip];
    text = ''
      choice="$(cliphist list | rofi -dmenu -i -p "Clipboard" -display-columns 2)" || exit 0
      if [ -n "''${WAYLAND_DISPLAY:-}" ]; then
        cliphist decode <<<"$choice" | wl-copy
      else
        cliphist decode <<<"$choice" | xclip -selection clipboard
      fi
    '';
  };
in {
  options.doom.home.desktop.clipboard.enable = lib.mkEnableOption "clipboard history in every desktop";

  config = lib.mkIf cfg.enable {
    home.packages = [pick pkgs.cliphist pkgs.wl-clipboard];

    systemd.user.services.doom-clipboard = {
      Unit = {
        Description = "Clipboard history";
        PartOf = ["graphical-session.target"];
        After = ["graphical-session.target"];
      };
      Service = {
        ExecStart = lib.getExe watch;
        Restart = "on-failure";
        RestartSec = 5;
      };
      Install.WantedBy = ["graphical-session.target"];
    };

    # In KDE: Meta+Shift+V. Window managers get the same shortcut from configs/home/keybinds.nix.
    xdg.desktopEntries.doom-clipboard = {
      name = "Clipboard history";
      exec = "doom-clipboard";
      icon = "edit-paste";
      categories = ["Utility"];
      settings.X-KDE-Shortcuts = "Meta+Shift+V";
    };
  };
}
