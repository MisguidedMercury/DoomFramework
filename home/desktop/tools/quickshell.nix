# Pop-up windows made with Quickshell and QML.
#
#   qs-wlogout      power menu (next to Waybar)
#   qs-keybinds     list of shortcuts for the window manager you are in
#   qs-cheatsheets  short guides, and the documentation of this configuration
#   qs-wallpapers   wallpaper picker (next to Waybar)
#   doom-overview   all workspaces at once (Hyprland)
{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.doom.home.desktop;
  scripts = ../../../packages/scripts;

  cheatsheets = pkgs.runCommand "doom-cheatsheets" {} ''
    cp -r ${../../../configs/home/cheatsheets} $out
    chmod -R u+w $out
    mkdir -p $out/doomframework
    cp ${../../../docs}/*.md $out/doomframework/
  '';

  # The shortcut list is written from the same data as the window manager settings.
  keyName = key:
    lib.concatStringsSep " + " (map (m:
        if m == "Mod"
        then "SUPER"
        else lib.toUpper m)
      key.mods
      ++ [(lib.removePrefix "XF86" key.key)]);
  category = key: let
    d = lib.toLower key.description;
    has = lib.any (word: lib.hasInfix word d);
  in
    if has ["volume" "mute" "track" "play" "brighter" "darker"]
    then "media"
    else if has ["screenshot" "color"]
    then "screenshots"
    else if has ["window" "workspace" "layout" "focus"]
    then "windows"
    else if key.key == "Return" || has ["browser" "file manager" "editor" "terminal"]
    then "apps"
    else "menus";
  keyList = wm:
    map (key: {
      keybind = keyName key;
      inherit (key) description;
      category = category key;
    }) (cfg.keybinds ++ cfg.wmKeybinds.${wm} or []);

  overviewSource = ../../../configs/home/quickshell/overview;
  overview = pkgs.writeShellApplication {
    name = "doom-overview";
    runtimeInputs = [pkgs.quickshell];
    text = ''
      case "''${1:-toggle}" in
        start) exec quickshell -p ${overviewSource} ;;
        toggle) exec quickshell ipc -p ${overviewSource} call overview toggle ;;
      esac
    '';
  };

  wallpaper = pkgs.writeShellApplication {
    name = "doom-wallpaper";
    runtimeInputs = with pkgs; [awww coreutils mpvpaper procps];
    text = ''
      # doom-wallpaper pick | restore | <picture or video>
      state="''${XDG_STATE_HOME:-$HOME/.local/state}/doom"
      saved="$state/wallpaper"
      mkdir -p "$state"

      case "''${1:-pick}" in
        pick) file="$(qs-wallpapers)" ;;
        restore) file="$(cat "$saved" 2>/dev/null || true)" ;;
        *) file="$(realpath "$1")" ;;
      esac
      [ "''${1:-pick}" = restore ] && [ ! -f "$file" ] && file="${cfg.theme.wallpaper}"
      [ -f "$file" ] || exit 0

      pkill -x mpvpaper || true
      case "$file" in
        *.mp4 | *.mkv | *.webm) mpvpaper -f -o "no-audio loop panscan=1.0" '*' "$file" ;;
        *)
          for _ in $(seq 50); do awww query >/dev/null 2>&1 && break; sleep 0.1; done
          awww img --resize crop --transition-type random "$file"
          ;;
      esac
      echo "$file" >"$saved"
    '';
  };
in {
  options.doom.home.desktop.wmKeybinds = lib.mkOption {
    type = lib.types.attrsOf (lib.types.listOf lib.types.attrs);
    default = {};
    internal = true;
    description = "Shortcuts that belong to one window manager, for the shortcut list.";
  };

  config = lib.mkIf (cfg.enabledWms != []) {
    home.packages = [
      overview
      wallpaper
      pkgs.quickshell
      (import (scripts + "/qs-wallpapers.nix") {inherit pkgs;})
      (import (scripts + "/qs-wlogout.nix") {inherit pkgs;})
      (import (scripts + "/qs-keybinds.nix") {
        inherit pkgs;
        session = lib.getExe cfg.session;
      })
      (import (scripts + "/qs-cheatsheets.nix") {inherit pkgs cheatsheets;})
    ];

    xdg.configFile = lib.listToAttrs (map (wm:
        lib.nameValuePair "doom/keybinds/${wm}.json" {text = builtins.toJSON (keyList wm);})
      cfg.enabledWms);

    systemd.user.services.doom-overview = lib.mkIf (lib.elem "hyprland" cfg.enabledWms) {
      Unit = {
        Description = "Workspace overview for Hyprland";
        PartOf = ["doom-session.target"];
        After = ["graphical-session.target"];
      };
      Service = {
        ExecCondition = "${lib.getExe cfg.session} is-wm hyprland";
        ExecStart = "${lib.getExe overview} start";
        Restart = "on-failure";
        RestartSec = 2;
      };
      Install.WantedBy = ["doom-session.target"];
    };
  };
}
