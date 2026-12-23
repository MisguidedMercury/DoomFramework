# Waybar, with the notification center, wallpaper and idle lock that Noctalia has built in.
#
# The styles in configs/home/waybar/styles were made for Hyprland. This file translates
# the chosen one for every other window manager and writes each result to
# ~/.config/doom/waybar/<window manager>/.
{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.doom.home.desktop;
  wms = lib.filter (wm: wm != "i3") cfg.enabledWms;
  c = config.lib.stylix.colors.withHashtag;

  style =
    (import (../../../configs/home/waybar/styles + "/${cfg.waybar.style}.nix") {
      inherit config lib pkgs;
      inherit (cfg.waybar) clock24h;
      inherit (cfg.apps) terminal;
    })
    .programs
    .waybar;
  # A style holds a list of bars, or a set of bars with names.
  bars =
    if builtins.isList style.settings
    then style.settings
    else lib.attrValues style.settings;

  # What each window manager calls the workspace and window title modules.
  modules = {
    hyprland = {
      workspaces = "hyprland/workspaces";
      window = "hyprland/window";
    };
    niri = {
      workspaces = "niri/workspaces";
      window = "niri/window";
    };
    sway = {
      workspaces = "sway/workspaces";
      window = "sway/window";
    };
    mango = {
      workspaces = "mango/workspaces";
      window = "mango/window";
    };
    river = {
      workspaces = "river/tags";
      window = "river/window";
    };
    # Qtile has no Waybar module, so a script shows its groups.
    qtile = {
      workspaces = "custom/qtile-groups";
      window = "wlr/taskbar";
    };
  };

  # "hyprland/workspaces#rw" -> "niri/workspaces#rw"
  rename = wm: name: let
    parts = lib.splitString "#" name;
    tag = lib.optionalString (lib.length parts > 1) "#${lib.last parts}";
    kind = lib.removePrefix "hyprland/" (lib.head parts);
  in
    if lib.hasPrefix "hyprland/" name && modules.${wm} ? ${kind}
    then modules.${wm}.${kind} + tag
    else name;

  # Hyprland's name for a workspace, in the words of the other window managers.
  names = wm: let
    label =
      {
        niri = "{index}";
        sway = "{name}";
        mango = "{index}";
      }
      .${
        wm
      };
  in
    builtins.replaceStrings
    (["{name}" "{id}"] ++ lib.optionals (wm == "mango") [" {windows}" "{windows}"])
    ([label label] ++ lib.optionals (wm == "mango") ["" ""]);

  settingsFor = wm: old:
    if wm == "hyprland"
    then old
    else let
      icons = old.format-icons or {};
      common =
        {format = names wm (old.format or "{name}");}
        // lib.optionalAttrs (icons != {}) {format-icons = {default = names wm "{name}";} // icons;}
        // lib.getAttrs (lib.filter (a: old ? ${a}) ["window-rewrite" "window-rewrite-default" "format-window-separator" "all-outputs"]) old;
    in
      {
        niri = common;
        sway = common // {disable-scroll = false;};
        mango = common // {on-click = "activate";};
        river = {
          num-tags = 9;
          hide-vacant = false;
        };
        qtile = {
          exec = "${lib.getExe qtileGroups}";
          return-type = "json";
          escape = false;
          on-scroll-up = "doom-shell workspace-prev";
          on-scroll-down = "doom-shell workspace-next";
        };
      }
      .${
        wm
      };

  taskbar = {
    format = "{icon}";
    icon-size = 18;
    on-click = "activate";
    on-click-middle = "close";
  };

  adaptBar = wm: bar: let
    lists = ["modules-left" "modules-center" "modules-right"];
    drop = name:
      name
      == "custom/qs_vid_wallpapers_apply" # the same as the wallpaper button
      || wm != "hyprland" && lib.elem name ["hyprland/language" "hyprland/submap"];
    renamed =
      lib.mapAttrs' (name: value: let
        kind = lib.head (lib.splitString "#" name);
      in
        lib.nameValuePair (rename wm name) (
          if lib.elem name lists
          then map (rename wm) (lib.filter (m: !(drop m)) value)
          else if lib.hasPrefix "group/" name
          then value // {modules = map (rename wm) (lib.filter (m: !(drop m)) (value.modules or []));}
          else if kind == "hyprland/workspaces"
          then settingsFor wm value
          else if wm == "qtile" && kind == "hyprland/window"
          then taskbar
          else value
        ))
      bar;
  in
    # A window title without settings still needs the taskbar settings in Qtile.
    lib.optionalAttrs (wm == "qtile") {"wlr/taskbar" = taskbar;} // renamed;

  # The styles call many scripts that belong to other setups. doom-shell does all of it.
  commands = {
    "hyprctl dispatch workspace e+1" = "doom-shell workspace-next";
    "hyprctl dispatch workspace e-1" = "doom-shell workspace-prev";
    "hyprctl dispatch workspace +1" = "doom-shell workspace-next";
    "hyprctl dispatch workspace -1" = "doom-shell workspace-prev";
    "hyprctl dispatch exit" = "doom-shell logout";
    "launch-nwg-menu" = "doom-shell launcher";
    "rofi-legacy.menu" = "doom-shell launcher";
    "rofi-launcher" = "doom-shell launcher";
    "pkill rofi || rofi -show drun -modi run,drun,filebrowser,window" = "doom-shell launcher";
    "nwg-drawer -mr 225 -ml 225 -mt 200 -mb 200 -is 48 --spacing 15" = "doom-shell launcher";
    "nwg-drawer -mb 200 -mt 200 -mr 200 -ml 200" = "doom-shell launcher";
    "list-keybinds" = "qs-keybinds";
    "task-waybar" = "doom-shell notifications";
    "theme-selector" = "doom-shell wallpaper";
    "qs-vid-wallpapers-apply" = "doom-shell wallpaper";
    "qs-wallpapers-apply" = "doom-shell wallpaper";
    "$HOME/.config/hypr/UserScripts/WallpaperSelect.sh" = "doom-shell wallpaper";
    "qs-wlogout" = "doom-shell power";
    "&& wlogout" = "&& doom-shell power";
    "$HOME/.config/hypr/scripts/Wlogout.sh" = "doom-shell power";
    "~/.config/waybar/scripts/power-menu.sh" = "doom-shell power";
    "$HOME/.config/hypr/scripts/LockScreen.sh" = "doom-shell lock";
    "\"hyprlock\"" = "\"doom-shell lock\"";
    "$HOME/.config/hypr/scripts/WaybarLayout.sh" = "doom-shell switch";
    "$HOME/.config/hypr/scripts/ChangeBlur.sh" = "true";
    "$HOME/.config/hypr/scripts/Volume.sh --inc" = "doom-shell volume-up";
    "$HOME/.config/hypr/scripts/Volume.sh --dec" = "doom-shell volume-down";
    "$HOME/.config/hypr/scripts/Volume.sh --toggle-mic" = "doom-shell mic-mute";
    "$HOME/.config/hypr/scripts/Volume.sh --toggle" = "doom-shell mute";
    "$HOME/.config/hypr/scripts/Volume.sh --mic-inc" = "wpctl set-volume @DEFAULT_AUDIO_SOURCE@ 5%+";
    "$HOME/.config/hypr/scripts/Volume.sh --mic-dec" = "wpctl set-volume @DEFAULT_AUDIO_SOURCE@ 5%-";
    "pulsemixer --toggle-mute" = "doom-shell mute";
    "$HOME/.config/hypr/scripts/Brightness.sh --inc" = "doom-shell brightness-up";
    "$HOME/.config/hypr/scripts/Brightness.sh --dec" = "doom-shell brightness-down";
    "light -A 5%" = "doom-shell brightness-up";
    "light -U 5%" = "doom-shell brightness-down";
    "$HOME/.config/hypr/scripts/WaybarScripts.sh --btop" = "${cfg.apps.terminal} -e btop";
    "$HOME/.config/hypr/scripts/WaybarScripts.sh --nvtop" = "${cfg.apps.terminal} -e btop";
    "gnome-system-monitor" = "${cfg.apps.terminal} -e btop";
    "blueman-manager" = "${cfg.apps.terminal} -e bluetuith";
    "./scripts/bluetooth-control" = "${cfg.apps.terminal} -e bluetuith";
    "./scripts/rofi-bluetooth" = "${cfg.apps.terminal} -e bluetuith";
    "$HOME/.config/hypr/scripts/rofi_bluetooth" = "${cfg.apps.terminal} -e bluetuith";
    "~/.config/waybar/scripts/bluetooth-menu.sh" = "${cfg.apps.terminal} -e bluetuith";
    "~/.config/waybar/scripts/wifi-menu.sh" = "${cfg.apps.terminal} -e nmtui";
    "bash ~/.config/scripts/wireless-menu.sh" = "nmtui";
    "vivaldi-stable https://youtube.com/thelinuxcast" = "${cfg.apps.browser}";
    "$HOME/.config/hypr/UserScripts/Weather.py" = "${weather}";
    "~/.local/bin/weather" = "${weather}";
  };
  fixCommands = let
    keys = lib.sort (a: b: lib.stringLength a > lib.stringLength b) (lib.attrNames commands);
  in
    builtins.replaceStrings keys (map (k: commands.${k}) keys);

  fixCss = wm:
    builtins.replaceStrings
    (
      {
        sway = ["button.active"];
        river = ["#workspaces" "button.active" "button.empty"];
        qtile = ["#workspaces"];
      }
      .${
        wm
      }
      or [
      ]
    )
    (
      {
        sway = ["button.focused"];
        river = ["#tags" "button.focused" "button:not(.occupied):not(.focused)"];
        qtile = ["#custom-qtile-groups"];
      }
      .${
        wm
      }
      or [
      ]
    );

  weather = pkgs.writeShellScript "doom-weather" ''
    exec ${pkgs.python3.withPackages (p: [p.requests])}/bin/python3 ${../../../configs/home/waybar/scripts/Weather.py}
  '';

  # Prints Qtile's groups for Waybar, once a second and after every change.
  qtileGroups = pkgs.writeShellApplication {
    name = "doom-qtile-groups";
    runtimeInputs = [pkgs.coreutils];
    text = ''
      while :; do
        groups="$(qtile cmd-obj -o root -f get_groups 2>/dev/null | ${pkgs.python3}/bin/python3 -c '
      import json, sys
      try:
          groups = json.load(sys.stdin)
      except ValueError:
          groups = {}
      out = []
      for name, group in groups.items():
          if name == "scratchpad":
              continue
          if group.get("screen") is not None:
              out.append(f"<span color=\"${c.base0D}\"><b>{name}</b></span>")
          elif group.get("windows"):
              out.append(f"<span color=\"${c.base05}\">{name}</span>")
          else:
              out.append(f"<span color=\"${c.base04}\" alpha=\"60%\">{name}</span>")
      print(json.dumps({"text": "  ".join(out), "tooltip": "Scroll to change group"}))
      ')"
        if [ "$groups" != "''${last:-}" ]; then
          echo "$groups"
          last="$groups"
        fi
        sleep 0.5
      done
    '';
  };

  condition = "${lib.getExe cfg.session} is-bar waybar";
  service = description: exec: {
    Unit = {
      Description = description;
      PartOf = ["doom-session.target"];
      After = ["graphical-session.target"];
    };
    Service = {
      ExecCondition = condition;
      ExecStart = exec;
      Restart = "on-failure";
      RestartSec = 1;
    };
    Install.WantedBy = ["doom-session.target"];
  };

  startBar = pkgs.writeShellScript "doom-waybar" ''
    dir="${config.xdg.configHome}/doom/waybar/$(${lib.getExe cfg.session} wm)"
    exec ${lib.getExe pkgs.waybar} -c "$dir/config.json" -s "$dir/style.css"
  '';
in {
  options.doom.home.desktop.waybar = {
    style = lib.mkOption {
      type = lib.types.enum (map (lib.removeSuffix ".nix") (lib.attrNames (builtins.readDir ../../../configs/home/waybar/styles)));
      default = "jak-catppuccin";
      description = "File name in configs/home/waybar/styles, without `.nix`.";
    };
    clock24h = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Show 16:30 instead of 4:30 PM. Not every style has this choice.";
    };
  };

  config = lib.mkIf (wms != []) {
    home.packages = with pkgs; [
      bluetuith
      btop
      cava
      pulseaudio # `pactl`, for the volume script
      swaynotificationcenter
      waybar
    ];

    xdg.configFile =
      lib.listToAttrs (lib.concatMap (wm: [
          (lib.nameValuePair "doom/waybar/${wm}/config.json" {
            text = fixCommands (builtins.toJSON (map (adaptBar wm) bars));
          })
          (lib.nameValuePair "doom/waybar/${wm}/style.css" {
            text = fixCss wm style.style;
          })
        ])
        wms)
      // {
        "waybar/scripts" = {
          source = ../../../configs/home/waybar/scripts;
          recursive = true;
        };
      };

    systemd.user.services = {
      waybar = service "Waybar" startBar;
      # Same name as the service in the package, so that this one replaces it. Otherwise
      # an early notification could start swaync next to Noctalia.
      swaync = service "Notification center" "${pkgs.swaynotificationcenter}/bin/swaync -c ${config.xdg.configHome}/doom/swaync/config.json -s ${config.xdg.configHome}/doom/swaync/style.css";
      doom-wallpaper = lib.recursiveUpdate (service "Wallpaper" "${pkgs.awww}/bin/awww-daemon") {
        Service.ExecStartPost = "${config.home.profileDirectory}/bin/doom-wallpaper restore";
      };
      doom-idle = service "Lock and turn off the screen when idle" (lib.concatStringsSep " " [
        "${pkgs.swayidle}/bin/swayidle -w"
        "timeout 900 '${config.home.profileDirectory}/bin/doom-shell lock'"
        "timeout 1200 '${config.home.profileDirectory}/bin/doom-shell screen-off'"
        "resume '${config.home.profileDirectory}/bin/doom-shell screen-on'"
        "before-sleep '${config.home.profileDirectory}/bin/doom-shell lock'"
        "lock '${config.home.profileDirectory}/bin/doom-shell lock'"
      ]);
    };
  };
}
