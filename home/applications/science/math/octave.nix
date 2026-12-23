{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.science.math.octave;
in {
  options.doom.home.apps.science.math.octave.enable = lib.mkEnableOption "GNU Octave";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.gnuplot
      pkgs.octave
    ];
  };
}
