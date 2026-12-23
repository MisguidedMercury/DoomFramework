{pkgs}:
pkgs.writeShellScriptBin "web-search" ''
  # check if rofi is already running
  if pidof rofi > /dev/null; then
    pkill rofi
  fi

  declare -A URLS

  URLS=(
    ["🌎 Search"]="https://search.brave.com/search?q="
    ["❄️  Unstable Packages"]="https://search.nixos.org/packages?channel=unstable&from=0&size=50&sort=relevance&type=packages&query="
    ["🎞️ YouTube"]="https://www.youtube.com/results?search_query="
    ["🦥 Arch Wiki"]="https://wiki.archlinux.org/title/"
    ["🐃 Gentoo Wiki"]="https://wiki.gentoo.org/index.php?title="
  )

  # List for rofi
  gen_list() {
    for i in "''${!URLS[@]}"
    do
      echo "$i"
    done
  }

  main() {
    # Pass the list to rofi
    platform=$( (gen_list) | ${pkgs.rofi}/bin/rofi -dmenu -config "''${XDG_CONFIG_HOME:-$HOME/.config}/rofi/config-long.rasi" )

    if [[ -n "$platform" && -n "''${URLS[$platform]+x}" ]]; then
      query=$( (echo ) | ${pkgs.rofi}/bin/rofi -dmenu -config "''${XDG_CONFIG_HOME:-$HOME/.config}/rofi/config-long.rasi" )

      if [[ -n "$query" ]]; then
        encoded=$(${pkgs.jq}/bin/jq -rn --arg q "$query" '$q|@uri')
        url="''${URLS[$platform]}$encoded"
        xdg-open "$url"
      else
        exit 0
      fi
    else
      exit 0
    fi
  }

  main

  exit 0
''
