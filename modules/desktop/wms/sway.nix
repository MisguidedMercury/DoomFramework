{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.doom.desktop.wms.sway;
  iioEnabled = config.doom.hardware.sensors.iio.enable or false;
in {
  options.doom.desktop.wms.sway = {
    enable = lib.mkEnableOption "Sway tiling Wayland compositor";
  };

  config = lib.mkIf cfg.enable {
    programs.sway = {
      enable = true;
      wrapperFeatures.gtk = true;
      # Sway refuses to start on the official NVIDIA driver without this.
      extraOptions = lib.optional config.doom.hardware.graphics.nvidia.enable "--unsupported-gpu";
    };

    systemd.user.services.sway-rot8 = lib.mkIf iioEnabled {
      description = "Sway IIO screen rotation daemon (rot8)";
      partOf = ["graphical-session.target"];
      after = ["graphical-session.target"];
      wantedBy = ["graphical-session.target"];
      unitConfig.ConditionEnvironment = "SWAYSOCK";
      serviceConfig = {
        Type = "simple";
        ExecStart = "${pkgs.rot8}/bin/rot8";
        Restart = "on-failure";
        RestartSec = 2;
      };
    };

    doom.desktop.portals.xdg = {
      extraPortals = [pkgs.xdg-desktop-portal-wlr];
      sessions.sway = ["wlr"];
    };
  };
}
