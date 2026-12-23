# Lock screen for Waybar sessions. Noctalia has its own.
{
  config,
  lib,
  ...
}: let
  cfg = config.doom.home.desktop;
  c = config.lib.stylix.colors;
in {
  config = lib.mkIf (lib.any (wm: wm != "i3") cfg.enabledWms) {
    programs.hyprlock = {
      enable = true;
      settings = {
        general.hide_cursor = true;

        background = [
          {
            path = "${cfg.theme.wallpaper}";
            blur_passes = 3;
            blur_size = 8;
          }
        ];

        label = [
          {
            text = "$TIME";
            font_size = 90;
            font_family = "Montserrat";
            color = "rgb(${c.base05})";
            position = "0, 200";
            halign = "center";
            valign = "center";
          }
        ];

        input-field = [
          {
            size = "300, 50";
            position = "0, -80";
            dots_center = true;
            fade_on_empty = false;
            font_color = "rgb(${c.base05})";
            inner_color = "rgb(${c.base01})";
            outer_color = "rgb(${c.base0D})";
            outline_thickness = 3;
            placeholder_text = "Password...";
          }
        ];
      };
    };
  };
}
