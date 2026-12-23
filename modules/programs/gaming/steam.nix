{
  config,
  lib,
  ...
}: let
  cfg = config.doom.programs.gaming.steam;
in {
  options.doom.programs.gaming = {
    steam.enable = lib.mkEnableOption "Steam";
  };

  config = lib.mkIf cfg.enable {
    programs.steam = {
      enable = true;
    };
  };
}
