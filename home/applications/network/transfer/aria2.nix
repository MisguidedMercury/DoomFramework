{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.network.transfer.aria2;
in {
  options.doom.home.apps.network.transfer.aria2.enable = lib.mkEnableOption "Aria2 Download tool";

  config = lib.mkIf cfg.enable {
    programs.aria2 = {
      enable = true;
      systemd.enable = true;
      settings = {
        enable-rpc = true;
        # Keep RPC bound to loopback. If exposing beyond localhost, configure rpc-secret via sops.
        rpc-listen-all = false;
        rpc-listen-port = 6800;
      };
    };

    programs.aria2p = {
      enable = true;
      settings = {
        host = "http://localhost";
        port = 6800;
      };
    };
  };
}
