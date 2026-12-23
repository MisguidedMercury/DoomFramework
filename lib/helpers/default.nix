{
  lib,
  inputs,
}: rec {
  # Every .nix file below a folder, as a list. This is what imports modules automatically.
  getFiles = dir:
    lib.filter
    (file: lib.hasSuffix ".nix" (toString file))
    (lib.filesystem.listFilesRecursive dir);

  wrapBin = pkgs: {
    pkg,
    name,
    target ? null,
    displayName ? null,
    hideTarget ? true,
    env ? {},
  }: let
    targetBin =
      if target != null
      then target
      else (pkg.meta.mainProgram or pkg.pname or pkg.name);
    envExports = lib.concatStringsSep "\n" (
      lib.mapAttrsToList (k: v: "export ${k}=${lib.escapeShellArg (toString v)}") env
    );
  in
    pkgs.symlinkJoin {
      name = "${name}-wrapped";
      paths = [
        (pkgs.writeShellScriptBin name ''
          ${envExports}
          exec ${pkg}/bin/${targetBin} "$@"
        '')
        pkg
      ];
      postBuild = ''
        ${lib.optionalString (hideTarget && name != targetBin) ''
          rm -f "$out/bin/${targetBin}" "$out/bin/.${targetBin}-wrapped"
        ''}
        if [ -f "$out/share/applications/${targetBin}.desktop" ]; then
          if [ -L "$out/share" ]; then
            target_share="$(readlink "$out/share")"
            rm "$out/share"
            mkdir -p "$out/share"
            for item in "$target_share"/*; do
              ln -s "$item" "$out/share/$(basename "$item")"
            done
          fi
          if [ -L "$out/share/applications" ]; then
            target_apps="$(readlink "$out/share/applications")"
            rm "$out/share/applications"
            mkdir -p "$out/share/applications"
            for item in "$target_apps"/*; do
              ln -s "$item" "$out/share/applications/$(basename "$item")"
            done
          fi
          rm -f "$out/share/applications/${targetBin}.desktop"
          cp "${pkg}/share/applications/${targetBin}.desktop" "$out/share/applications/${name}.desktop"
          chmod u+w "$out/share/applications/${name}.desktop"
          sed -i "s|^Exec=${targetBin}\([[:space:]]\|$\)|Exec=${name}\1|g" "$out/share/applications/${name}.desktop"
          ${lib.optionalString (displayName != null) ''
          sed -i "s|^Name=.*|Name=${displayName}|g" "$out/share/applications/${name}.desktop"
        ''}
        fi
      '';
    };

  # Build one machine from hosts/<host>/configuration.nix.
  mkSystem = {
    host,
    system ? "x86_64-linux",
    modules ? [],
    specialArgs ? {},
  }:
    lib.nixosSystem {
      modules =
        [
          inputs.self.nixosModules.default
          ../../hosts/${host}/configuration.nix
          {
            nixpkgs.hostPlatform = lib.mkDefault system;
            nixpkgs.config.allowUnfree = true;
            doom.network.stack.networking.hostname = lib.mkDefault host;
          }
        ]
        ++ modules;

      specialArgs =
        {
          inherit inputs host getFiles wrapBin;
        }
        // specialArgs;
    };
}
