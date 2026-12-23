# A broad set of fonts. Without them, some windows fall back to ugly bitmap fonts.
{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.doom.system.locale.fonts;
in {
  options.doom.system.locale.fonts = {
    enable = lib.mkEnableOption "fonts for all languages, emoji, documents and code";

    microsoft = lib.mkEnableOption "Microsoft's own fonts (Arial, Calibri and others). They are not free software";

    extra = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [];
      example = lib.literalExpression "[ pkgs.eb-garamond ]";
      description = "More font packages.";
    };
  };

  config = lib.mkIf cfg.enable {
    fonts = {
      enableDefaultPackages = true;
      fontDir.enable = true;

      packages = with pkgs;
        [
          # Text in every language
          inter
          noto-fonts
          noto-fonts-cjk-sans
          noto-fonts-color-emoji
          liberation_ttf # same widths as Arial, Times New Roman and Courier New
          dejavu_fonts

          # Code
          jetbrains-mono
          nerd-fonts.jetbrains-mono
          fira-code
          fira-code-symbols

          # Icons in bars and menus
          font-awesome
          material-symbols
        ]
        ++ lib.optionals cfg.microsoft [corefonts vista-fonts]
        ++ cfg.extra;

      fontconfig.defaultFonts = {
        sansSerif = ["Noto Sans" "Liberation Sans"];
        serif = ["Noto Serif" "Liberation Serif"];
        monospace = ["JetBrains Mono" "DejaVu Sans Mono"];
        emoji = ["Noto Color Emoji"];
      };
    };
  };
}
