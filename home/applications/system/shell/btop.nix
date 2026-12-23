{
  config,
  lib,
  ...
}: let
  cfg = config.doom.home.apps.system.shell.btop;
in {
  options.doom.home.apps.system.shell.btop.enable = lib.mkEnableOption "Btop system monitor";

  config = lib.mkIf cfg.enable {
    programs.btop = {
      enable = true;
      settings = {
        vim_keys = true;
        rounded_corners = true;
        proc_tree = true;
        show_gpu_info = "on";
        show_uptime = true;
        show_coretemp = true;
        cpu_sensor = "auto";
        show_disks = true;
        only_physical = true;
        io_mode = true;
        io_graph_combined = false;
      };
    };
  };
}
