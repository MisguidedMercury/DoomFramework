{
  config,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.development.tools.git;
in {
  options.doom.home.apps.development.tools.git = {
    enable = lib.mkEnableOption "Git and the GitHub command line (`gh`)";
    userName = lib.mkOption {
      type = lib.types.str;
      description = "Name on commits. Comes from `doom.user.fullName`.";
    };
    userEmail = lib.mkOption {
      type = lib.types.str;
      description = "Email address on commits. Comes from `doom.user.email`.";
    };
    editor = lib.mkOption {
      type = lib.types.str;
      default = "nano";
      description = "Command that Git opens to edit messages.";
    };
    signByDefault = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Sign commits by default with SSH key";
    };
    allowedSigners = lib.mkOption {
      type = lib.types.lines;
      default = "";
      description = "Content of the ~/.ssh/allowed_signers file";
    };
  };

  config = lib.mkIf cfg.enable {
    # `gh auth login` once, and Git can use GitHub without asking for a password.
    programs.gh = {
      enable = true;
      gitCredentialHelper.enable = true;
    };

    programs.git = {
      enable = true;
      lfs.enable = true;

      signing = {
        format = "ssh";
        signByDefault = cfg.signByDefault;
      };

      settings = {
        user = {
          name = cfg.userName;
          email = cfg.userEmail;
        };
        init = {
          defaultBranch = "main";
        };
        push = {
          autoSetupRemote = true;
        };
        core = {
          inherit (cfg) editor;
        };
        gpg.ssh = {
          allowedSignersFile = "~/.ssh/allowed_signers";
          defaultKeyCommand = "sh -c 'ssh-add -L | sed s/^/key::/'";
        };
      };
    };

    home.file.".ssh/allowed_signers" = lib.mkIf (cfg.allowedSigners != "") {
      text = cfg.allowedSigners;
    };
  };
}
