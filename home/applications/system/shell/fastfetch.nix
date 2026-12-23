{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.doom.home.apps.system.shell.fastfetch;

  osAgeScript = pkgs.writeShellScript "fastfetch-os-age" ''
    birth=$(${pkgs.coreutils}/bin/stat -c %W / 2>/dev/null || echo 0)
    if [ "''${birth:-0}" -le 0 ] 2>/dev/null; then
      birth=$(${pkgs.coreutils}/bin/stat -c %Y /nix/var/nix/profiles/system-1-link 2>/dev/null || echo 0)
    fi
    if [ "''${birth:-0}" -gt 0 ] 2>/dev/null; then
      days=$(( ($(${pkgs.coreutils}/bin/date +%s) - birth) / 86400 ))
      if [ "$days" -eq 1 ]; then
        echo "1 day"
      else
        echo "$days days"
      fi
    else
      echo "unknown"
    fi
  '';
in {
  options.doom.home.apps.system.shell.fastfetch.enable = lib.mkEnableOption "Fastfetch, a summary of the machine";

  config = lib.mkIf cfg.enable {
    programs.fastfetch = {
      enable = true;

      settings = {
        display = {
          color = {
            keys = "35";
            output = "95";
          };
          separator = " ➜  ";
        };

        logo = {
          source = ../../../../configs/home/fastfetch/nixos.png;
          type = "kitty-direct";
          height = 10;
          width = 20;
          padding = {
            top = 2;
            left = 2;
          };
        };

        modules = [
          "break"
          {
            type = "os";
            key = "OS";
            keyColor = "31";
          }
          {
            type = "kernel";
            key = " ├  ";
            keyColor = "31";
          }
          {
            type = "packages";
            key = " ├ 󰏖 ";
            keyColor = "31";
          }
          {
            type = "shell";
            key = " └  ";
            keyColor = "31";
          }
          "break"
          {
            type = "wm";
            key = "WM   ";
            keyColor = "32";
          }
          {
            type = "wmtheme";
            key = " ├ 󰉼 ";
            keyColor = "32";
          }
          {
            type = "icons";
            key = " ├ 󰀻 ";
            keyColor = "32";
          }
          {
            type = "cursor";
            key = " ├  ";
            keyColor = "32";
          }
          {
            type = "terminal";
            key = " ├  ";
            keyColor = "32";
          }
          {
            type = "terminalfont";
            key = " └  ";
            keyColor = "32";
          }
          "break"
          {
            type = "host";
            format = "{5} {1} Type {2}";
            key = "PC   ";
            keyColor = "33";
          }
          {
            type = "cpu";
            format = "{1} ({3}) @ {7}";
            key = " ├  ";
            keyColor = "33";
          }
          {
            type = "gpu";
            format = "{1} {2} @ {12} GHz";
            key = " ├ 󰢮 ";
            keyColor = "33";
          }
          {
            type = "memory";
            key = " ├  ";
            keyColor = "33";
          }
          {
            type = "disk";
            key = " ├ 󰋊 ";
            keyColor = "33";
          }
          {
            type = "monitor";
            key = " ├  ";
            keyColor = "33";
          }
          {
            type = "player";
            key = " ├ 󰥠 ";
            keyColor = "33";
          }
          {
            type = "media";
            key = " └ 󰝚 ";
            keyColor = "33";
          }
          "break"
          {
            type = "uptime";
            key = "   Uptime   ";
          }
          {
            type = "command";
            key = "   OS Age   ";
            text = "${osAgeScript}";
          }
        ];
      };
    };
  };
}
