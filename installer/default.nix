{
  pkgs,
  inputs,
}: let
  diskoPkg = inputs.disko.packages.${pkgs.stdenv.hostPlatform.system}.disko;

  doomInstall = pkgs.writeShellApplication {
    name = "doom-install";
    runtimeInputs = [
      diskoPkg
      pkgs.ssh-to-age
      pkgs.openssh
      pkgs.nixos-install-tools
      pkgs.coreutils
      pkgs.gnugrep
      pkgs.gnused
      pkgs.util-linux
    ];
    text = builtins.readFile ./install.sh;
  };

  doomRecover = pkgs.writeShellApplication {
    name = "doom-recover";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.cryptsetup
      pkgs.systemd
      pkgs.util-linux
    ];
    text = builtins.readFile ./recover.sh;
  };
in {
  inherit doomInstall doomRecover;
}
