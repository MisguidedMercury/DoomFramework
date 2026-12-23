# Connects the system to the user's own settings in hosts/<host>/home.nix.
{
  config,
  lib,
  inputs,
  host,
  getFiles,
  wrapBin,
  ...
}: let
  cfg = config.doom.system.runtime.home_manager;
  user = config.doom.user;
in {
  imports = [
    inputs.home-manager.nixosModules.home-manager
  ];

  options.doom.system.runtime.home_manager = {
    enable = lib.mkEnableOption "Home Manager, which manages apps and dotfiles for the user";
  };

  config = lib.mkIf cfg.enable {
    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      backupFileExtension = "backup";
      extraSpecialArgs = {
        inherit inputs host getFiles wrapBin;
      };
      sharedModules = [
        ../../../home/home.nix
      ];

      users.${user.name} = {
        imports = [../../../hosts/${host}/home.nix];

        programs.home-manager.enable = true;

        home = {
          username = user.name;
          homeDirectory = "/home/${user.name}";
          stateVersion = config.system.stateVersion;
          sessionPath = ["$HOME/.local/bin"];
        };

        doom.home.apps.development.tools.git = {
          userName = lib.mkDefault user.fullName;
          userEmail = lib.mkDefault user.email;
        };
      };
    };
  };
}
