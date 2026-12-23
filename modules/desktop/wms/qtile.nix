{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.doom.desktop.wms.qtile;
  qtile = cfg.package.override {
    extraPackages = cfg.extraPackages cfg.package.pythonModule.pkgs;
  };
in {
  options.doom.desktop.wms.qtile = {
    enable = lib.mkEnableOption "Qtile, a tiling window manager in Python, on Wayland";

    package = lib.mkPackageOption pkgs ["python3" "pkgs" "qtile"] {};

    extraPackages = lib.mkOption {
      type = lib.types.functionTo (lib.types.listOf lib.types.package);
      default = _: [];
      defaultText = lib.literalExpression "p: []";
      example = lib.literalExpression "p: [p.qtile-extras]";
      description = "Python packages that config.py can import.";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [qtile];

    # The NixOS option for Qtile would also list an X11 session with the same name,
    # and Noctalia and Waybar do not work there.
    services.displayManager.sessionPackages = [
      (pkgs.writeTextFile {
        name = "qtile-wayland-session";
        destination = "/share/wayland-sessions/qtile.desktop";
        text = ''
          [Desktop Entry]
          Name=Qtile
          Comment=Tiling window manager in Python
          Exec=${lib.getExe qtile} start -b wayland
          Type=Application
          DesktopNames=qtile
        '';
        derivationArgs.passthru.providedSessions = ["qtile"];
      })
    ];

    programs.xwayland.enable = true; # for apps that only know X11

    doom.desktop.portals.xdg = {
      extraPortals = [pkgs.xdg-desktop-portal-wlr];
      sessions.qtile = ["wlr"];
    };
  };
}
