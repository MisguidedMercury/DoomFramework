# What starts after you log in to a window manager. KDE, COSMIC and GNOME do not use this.
#
#   window manager -> doom-session <name> -> doom-session.target -> bar, notifications, idle lock
#
# `doom-shell` is the command behind the shortcuts. It talks to the bar that is running.
{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.doom.home.desktop;
  bars = cfg.bars // {i3 = "none";};

  session = pkgs.writeShellApplication {
    name = "doom-session";
    runtimeInputs = with pkgs; [coreutils dbus systemd];
    text = ''
      run="''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/doom"
      state="''${XDG_STATE_HOME:-$HOME/.local/state}/doom"

      wm() { cat "$run/wm" 2>/dev/null || echo none; }

      # A choice made with `doom-shell switch` wins over home.nix.
      bar() {
        local wm
        wm="$(wm)"
        if [ -s "$state/bar-$wm" ]; then
          cat "$state/bar-$wm"
          return
        fi
        case "$wm" in
      ${lib.concatStringsSep "\n" (lib.mapAttrsToList (wm: bar: "    ${wm}) echo ${bar} ;;") bars)}
          *) echo none ;;
        esac
      }

      case "''${1:-}" in
        wm) wm ;;
        bar) bar ;;
        is-bar) [ "$(bar)" = "''${2:-}" ] ;;
        is-wm) [ "$(wm)" = "''${2:-}" ] ;;
        hyprland | niri | sway | mango | river | qtile | i3)
          mkdir -p "$run"
          echo "$1" >"$run/wm"
          dbus-update-activation-environment --systemd --all 2>/dev/null
          systemctl --user stop doom-session.target
          systemctl --user start --no-block doom-session.target
          ;;
        *)
          echo "Usage: doom-session <window manager> | wm | bar | is-bar <name> | is-wm <name>" >&2
          exit 2
          ;;
      esac
    '';
  };

  shell = pkgs.writeShellApplication {
    name = "doom-shell";
    # Commands of the window managers themselves come from the system.
    runtimeInputs = with pkgs; [
      brightnessctl
      coreutils
      grim
      libnotify
      session
      slurp
      swappy
      systemd
      wireplumber
      wlopm
    ];
    excludeShellChecks = ["SC2016"];
    text = ''
      wm="$(doom-session wm)"
      state="''${XDG_STATE_HOME:-$HOME/.local/state}/doom"
      shots="$(xdg-user-dir PICTURES 2>/dev/null || echo "$HOME/Pictures")/Screenshots"

      noctalia_runs() { systemctl --user is-active --quiet noctalia.service; }

      # either <noctalia command> -- <command without Noctalia>
      either() {
        local first=()
        while [ "$1" != "--" ]; do
          first+=("$1")
          shift
        done
        shift
        if noctalia_runs; then noctalia msg "''${first[@]}"; else "$@"; fi
      }

      lock() {
        if [ "$wm" = i3 ]; then i3lock -c 000000; else pidof hyprlock >/dev/null || hyprlock; fi
      }
      shot() {
        mkdir -p "$shots"
        local file
        file="$shots/$(date +%Y-%m-%d_%H-%M-%S).png"
        if [ "$wm" = i3 ]; then
          if [ "$1" = area ]; then maim -s "$file"; else maim "$file"; fi
          xclip -selection clipboard -t image/png "$file"
        elif [ "$1" = area ]; then
          local area
          area="$(slurp)" || exit 0
          grim -g "$area" - | swappy -f -
        else
          grim "$file"
          wl-copy <"$file"
          notify-send -i "$file" "Screenshot saved and copied" "$file"
        fi
      }
      step() {
        case "$wm:$1" in
          hyprland:next) hyprctl dispatch 'hl.dsp.focus({ workspace = "e+1" })' ;;
          hyprland:prev) hyprctl dispatch 'hl.dsp.focus({ workspace = "e-1" })' ;;
          niri:next) niri msg action focus-workspace-down ;;
          niri:prev) niri msg action focus-workspace-up ;;
          sway:next) swaymsg workspace next ;;
          sway:prev) swaymsg workspace prev ;;
          mango:next) mmsg dispatch viewtoright,0 ;;
          mango:prev) mmsg dispatch viewtoleft,0 ;;
          qtile:next) qtile cmd-obj -o screen -f next_group ;;
          qtile:prev) qtile cmd-obj -o screen -f prev_group ;;
        esac
      }

      case "''${1:-help}" in
        launcher) either panel-toggle launcher -- rofi -show drun ;;
        clipboard) either panel-toggle clipboard -- doom-clipboard ;;
        control-center) either panel-toggle control-center -- swaync-client -t -sw ;;
        notifications) either panel-toggle control-center notifications -- swaync-client -t -sw ;;
        settings) either settings-toggle -- doom-shell switch ;;
        wallpaper) either panel-toggle wallpaper -- doom-wallpaper pick ;;
        power) either panel-toggle session -- qs-wlogout ;;
        lock) either session lock -- lock ;;
        screenshot) either screenshot-region -- shot area ;;
        screenshot-full) either screenshot-fullscreen -- shot all ;;
        volume-up) either volume-up -- wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+ ;;
        volume-down) either volume-down -- wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- ;;
        mute) either volume-mute -- wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle ;;
        mic-mute) either mic-mute -- wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle ;;
        brightness-up) either brightness-up -- brightnessctl set 5%+ ;;
        brightness-down) either brightness-down -- brightnessctl set 5%- ;;
        screen-off) wlopm --off '*' ;;
        screen-on) wlopm --on '*' ;;
        workspace-next) step next ;;
        workspace-prev) step prev ;;
        overview)
          case "$wm" in
            hyprland) doom-overview toggle ;;
            niri) niri msg action toggle-overview ;;
            mango) mmsg dispatch toggleworkspaceoverview,all ;;
            *) rofi -show window ;;
          esac
          ;;
        switch)
          if [ "$wm" = i3 ]; then
            echo "i3 runs on X11 and uses its own bar." >&2
            exit 1
          fi
          current="$(doom-session bar)"
          next="''${2:-}"
          if [ -z "$next" ]; then
            if [ "$current" = noctalia ]; then next=waybar; else next=noctalia; fi
          fi
          mkdir -p "$state"
          case "$next" in
            noctalia | waybar | none) echo "$next" >"$state/bar-$wm" ;;
            default) rm -f "$state/bar-$wm" ;; # back to what home.nix says
            *)
              echo "Usage: doom-shell switch [noctalia|waybar|none|default]" >&2
              exit 2
              ;;
          esac
          systemctl --user restart doom-session.target
          ;;
        logout)
          systemctl --user stop doom-session.target
          rm -f "''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/doom/wm"
          case "$wm" in
            hyprland) hyprctl dispatch 'hl.dsp.exit()' ;;
            niri) niri msg action quit --skip-confirmation ;;
            sway) swaymsg exit ;;
            mango) mmsg dispatch quit ;;
            river) riverctl exit ;;
            qtile) qtile cmd-obj -o root -f shutdown ;;
            i3) i3-msg exit ;;
          esac
          ;;
        *)
          sed -n 's/^  *\([a-z-]*\)) .*/\1/p' "$0" | sort -u
          ;;
      esac
    '';
  };
in {
  options.doom.home.desktop.session = lib.mkOption {
    type = lib.types.package;
    internal = true;
    readOnly = true;
    default = session;
    description = "The `doom-session` command.";
  };

  config = lib.mkIf (cfg.enabledWms != []) {
    doom.home.desktop.clipboard.enable = lib.mkDefault true;

    home.packages =
      [session shell]
      ++ (with pkgs; [
        brightnessctl
        hyprpicker
        networkmanagerapplet
        pavucontrol
        playerctl
        rofimoji
        wl-clipboard
        (import ../../packages/scripts/web-search.nix {inherit pkgs;})
        (import ../../packages/scripts/note.nix {inherit pkgs;})
        (import ../../packages/scripts/note-from-clipboard.nix {inherit pkgs;})
      ]);

    home.file."Pictures/Wallpapers" = {
      source = ../../wallpapers;
      recursive = true;
    };

    xdg.configFile."swappy/config".text = ''
      [Default]
      save_dir=$HOME/Pictures/Screenshots
      save_filename_format=%Y-%m-%d_%H-%M-%S.png
      early_exit=true
    '';

    systemd.user.targets.doom-session = {
      Unit = {
        Description = "DoomFramework window manager session";
        BindsTo = ["graphical-session.target"];
        Wants = ["graphical-session-pre.target" "xdg-desktop-autostart.target"];
        After = ["graphical-session-pre.target"];
      };
    };
  };
}
