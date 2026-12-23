{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.office.tools.bento_pdf;

  bentoLauncher = pkgs.writeShellScriptBin "bentopdf" ''
    PORT="37281"
    ${pkgs.systemd}/bin/systemctl --user start bentopdf.service
    for _ in $(seq 1 20); do
      if ${pkgs.iproute2}/bin/ss -tuln | grep -q ":$PORT "; then
        break
      fi
      sleep 0.1
    done
    exec ${pkgs.xdg-utils}/bin/xdg-open "http://127.0.0.1:$PORT"
  '';
in {
  options.doom.home.apps.office.tools.bento_pdf.enable = lib.mkEnableOption "Bentopdf";

  config = lib.mkIf cfg.enable {
    home.packages = [
      bentoLauncher
    ];

    systemd.user.services.bentopdf = {
      Unit.Description = "BentoPDF local static server";
      Service = {
        ExecStart = "${pkgs.caddy}/bin/caddy file-server --root ${pkgs.bentopdf} --listen 127.0.0.1:37281";
        Restart = "on-failure";
      };
    };

    xdg.desktopEntries.bentopdf = {
      name = "BentoPDF";
      genericName = "PDF Toolkit";
      comment = "Privacy-first PDF toolkit";
      icon = "${pkgs.bentopdf}/favicon.ico";
      exec = "${bentoLauncher}/bin/bentopdf";
      terminal = false;
      categories = ["Office" "Utility"];
    };
  };
}
