# Writes docs/options.md, the list of every DoomFramework option:
#   nix build .#options && cat result > docs/options.md
{
  lib,
  pkgs,
  options,
}: let
  root = toString ../.;
  home = options.home-manager.users.type.getSubOptions [];

  # Only our own options, without internal ones.
  collect = tree:
    lib.filter (o: o.visible && !o.internal && lib.hasPrefix "doom." o.name)
    (lib.optionAttrSetToDocList tree);

  text = value:
    if value ? _type
    then value.text
    else lib.generators.toPretty {} value;
  # "Whether to enable Tailscale feature set." -> "Turn on Tailscale."
  plain = lib.replaceStrings ["Whether to enable " " feature set"] ["Turn on " ""];
  oneLine = s: lib.concatStringsSep " " (lib.filter (x: x != "") (lib.splitString "\n" (lib.trim s)));
  # Computed defaults are long code. The module file shows them better.
  short = s:
    if lib.hasInfix "\n" s || lib.stringLength s > 90
    then "(see the file)"
    else "`${lib.replaceStrings ["|" root] ["\\|" "."] s}`";

  row = o: "| `${lib.replaceStrings ["|"] ["\\|"] o.name}` | ${lib.replaceStrings ["|"] ["\\|"] (plain (oneLine (
    if builtins.isString (o.description or null)
    then o.description
    else o.description.text or ""
  )))} | ${lib.optionalString (o ? default) (short (text o.default))} |";

  # doom.network.vpn.tailscale.enable -> doom.network
  # doom.home.apps.media.audio.spotify.enable -> doom.home.apps.media
  group = o: let
    parts = o.loc;
    depth =
      if lib.elemAt parts 1 != "home"
      then 2
      else if lib.elemAt parts 2 == "apps"
      then 4
      else 3;
  in
    lib.concatStringsSep "." (lib.take depth parts);

  section = opts: let
    groups = lib.groupBy group opts;
  in
    lib.concatMapStringsSep "\n" (name: ''
      ### ${name}

      | Option | What it does | Default |
      | --- | --- | --- |
      ${lib.concatMapStringsSep "\n" row groups.${name}}
    '') (lib.attrNames groups);
in
  pkgs.writeText "options.md" ''
    # All options

    Made from the modules themselves. Rebuild this page after changing a module:

    ```sh
    nix build .#options && cat result > docs/options.md
    ```

    ## System options

    These go in `hosts/<host>/configuration.nix`.

    ${section (collect {inherit (options) doom;})}
    ## Your apps and desktop

    These go in `hosts/<host>/home.nix`.

    ${section (collect {inherit (home) doom;})}
  ''
