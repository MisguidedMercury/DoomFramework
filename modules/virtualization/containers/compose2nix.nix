{
  config,
  inputs,
  lib,
  ...
}: let
  cfg = config.doom.virtualization.containers.compose2nix;
in {
  options.doom.virtualization.containers.compose2nix.enable = lib.mkEnableOption "Compose2nix";

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [
      inputs.compose2nix.packages.x86_64-linux.default
    ];
  };
}
