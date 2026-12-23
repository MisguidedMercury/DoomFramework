{
  config,
  lib,
  ...
}: let
  cfg = config.doom.system.storage.trash;
in {
  options.doom.system.storage = {
    trash.enable = lib.mkEnableOption "Trash";
  };

  config = lib.mkIf cfg.enable {
    services.gvfs.enable = true;
    services.tumbler.enable = true;
    services.udisks2.enable = true;
  };
}
