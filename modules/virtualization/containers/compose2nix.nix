{
  config,
  inputs,
  lib,
  pkgs,
  ...
}: let
  cfg = config.doom.virtualization.containers.compose2nix;
in {
  options.doom.virtualization.containers.compose2nix.enable = lib.mkEnableOption "Compose2nix";

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [
      inputs.compose2nix.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
  };
}
