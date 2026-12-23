# Small helpers for the files in home/desktop/wms.
{lib}: rec {
  # The number keys 1 to 0 for workspaces 1 to 10.
  numbers = lib.genList (i: i + 1) 10;
  key10 = n: toString (lib.mod n 10);

  # Each direction with its arrow key and its Vim key.
  directions = [
    {
      name = "left";
      keys = ["Left" "H"];
    }
    {
      name = "down";
      keys = ["Down" "J"];
    }
    {
      name = "up";
      keys = ["Up" "K"];
    }
    {
      name = "right";
      keys = ["Right" "L"];
    }
  ];

  eachDirection = f: lib.concatMap (d: lib.concatMap (key: f d.name key) d.keys) directions;

  bind = mods: key: description: action: {inherit mods key description action;};

  # chord {Mod = "SUPER";} "+" ["Mod" "Shift"] "Q" -> "SUPER+SHIFT+Q"
  chord = names: separator: mods: key: lib.concatStringsSep separator (map (m: names.${m}) mods ++ [key]);
}
