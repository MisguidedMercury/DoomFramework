{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.doom.home.apps.development.langs.rust;
in {
  options.doom.home.apps.development.langs.rust.enable = lib.mkEnableOption "Rust through rustup, with GCC as the linker";

  config = lib.mkIf cfg.enable {
    home.packages = [
      # Run `rustup default stable` once. rustup then provides cargo, rustc, rustfmt and rust-analyzer.
      pkgs.rustup
      pkgs.gcc
    ];
  };
}
