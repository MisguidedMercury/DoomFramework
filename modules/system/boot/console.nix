{
  config,
  lib,
  ...
}: {
  options = {
    doom.system.boot.console.keymap = lib.mkOption {
      type = lib.types.str;
      default = "us";
      description = "Keyboard layout for the system console.";
    };
  };

  config = {
    console.keyMap = config.doom.system.boot.console.keymap;
  };
}
