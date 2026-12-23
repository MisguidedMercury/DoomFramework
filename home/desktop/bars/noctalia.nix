# Noctalia: bar, launcher, notifications, lock screen and wallpaper in one.
{
  config,
  lib,
  ...
}: let
  cfg = config.doom.home.desktop;
  isBar = "${lib.getExe cfg.session} is-bar noctalia";
in {
  options.doom.home.desktop.noctalia.settings = lib.mkOption {
    type = lib.types.attrs;
    default = {};
    example = {bar.main.position = "bottom";};
    description = ''
      Noctalia settings, see https://docs.noctalia.dev/v5/. What you change in its own
      settings window is saved separately and wins over these.
    '';
  };

  config = lib.mkIf (lib.any (wm: wm != "i3") cfg.enabledWms) {
    programs.noctalia = {
      enable = true;
      settings =
        lib.recursiveUpdate {
          shell = {
            clipboard_enabled = true;
            setup_wizard_enabled = false; # its answers would replace the colors of the theme
            polkit_agent = false; # doom.security.auth.polkit does this
          };
          accessibility.ui_scale = 1.0;
          bar.default.scale = 1.0;
          wallpaper = {
            directory = "${config.home.homeDirectory}/Pictures/Wallpapers";
            default.path = "${cfg.theme.wallpaper}";
          };
          idle.behavior = {
            lock = {
              enabled = true;
              timeout = 900;
              action = "lock";
            };
            screen-off = {
              enabled = true;
              timeout = 1200;
              action = "screen_off";
            };
          };
        }
        cfg.noctalia.settings;
    };

    systemd.user.services.noctalia = {
      Unit = {
        Description = "Noctalia";
        PartOf = ["doom-session.target"];
        After = ["graphical-session.target"];
      };
      Service = {
        ExecCondition = isBar;
        ExecStart = lib.getExe config.programs.noctalia.package;
        Restart = "on-failure";
        RestartSec = 1;
      };
      Install.WantedBy = ["doom-session.target"];
    };
  };
}
