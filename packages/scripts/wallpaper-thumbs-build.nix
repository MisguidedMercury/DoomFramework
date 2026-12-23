{pkgs}:
pkgs.writeShellScriptBin "wallpaper-thumbs-build" ''
    set -euo pipefail

    DIR="''${WALL_DIR:-$HOME/Pictures/Wallpapers}"
    CACHE="''${WALL_CACHE_DIR:-''${XDG_CACHE_HOME:-$HOME/.cache}/wallthumbs}"
    SIZE="''${WALL_THUMB_SIZE:-256}"
    PARALLEL="''${WALL_PARALLEL:-0}"
    QUIET="0"

    usage() {
      cat <<EOF
  Usage: wallpaper-thumbs-build [options]

  Options:
    -d DIR   Wallpapers directory (default: $HOME/Pictures/Wallpapers)
    -t DIR   Thumbnail cache directory (default: $XDG_CACHE_HOME/wallthumbs)
    -s N     Thumb size in px (square) (default: 256)
    -p N     Parallel jobs (0 = serial) (default: 0)
    -q       Quiet mode
    -h       Show help
  EOF
    }

    while getopts ":d:t:s:p:qh" opt; do
      case "$opt" in
        d) DIR="$OPTARG" ;;
        t) CACHE="$OPTARG" ;;
        s) SIZE="$OPTARG" ;;
        p) PARALLEL="$OPTARG" ;;
        q) QUIET="1" ;;
        h) usage; exit 0 ;;
        :) echo "Missing argument for -$OPTARG" >&2; exit 2 ;;
        \?) echo "Unknown option -$OPTARG" >&2; usage; exit 2 ;;
      esac
    done

    if [ ! -d "$DIR" ]; then
      echo "Wallpapers directory not found: $DIR" >&2
      exit 1
    fi

    mkdir -p "$CACHE"

    # Gather images deterministically; follow symlinks and ignore errors
    mapfile -d "" -t IMAGES < <( { ${pkgs.findutils}/bin/find -L "$DIR" \
        \( -type f -o -xtype f \) \
        \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' -o -iname '*.avif' -o -iname '*.bmp' -o -iname '*.tiff' \) \
        -print0 2>/dev/null || true; } \
      | ${pkgs.coreutils}/bin/sort -z )

    if [ "''${#IMAGES[@]}" -eq 0 ]; then
      exit 0
    fi

    build_one() {
      local img="$1"
      local hash out
      hash=$(${pkgs.coreutils}/bin/printf "%s" "$img" | ${pkgs.coreutils}/bin/sha256sum | ${pkgs.coreutils}/bin/cut -d' ' -f1)
      out="$CACHE/$hash.png"
      if [ -f "$out" ]; then
        return 0
      fi
      ${pkgs.imagemagick}/bin/magick "$img" -auto-orient -thumbnail "''${SIZE}x''${SIZE}>" \
        -background none -gravity center -extent "''${SIZE}x''${SIZE}" "$out" 2>/dev/null || true
      if [ "$QUIET" != "1" ]; then
        echo "thumb: $out"
      fi
    }

    if [ "$PARALLEL" -gt 1 ] 2>/dev/null; then
      running=0
      for img in "''${IMAGES[@]}"; do
        build_one "$img" &
        running=$((running + 1))
        if [ "$running" -ge "$PARALLEL" ]; then
          wait -n || true
          running=$((running - 1))
        fi
      done
      wait || true
    else
      for img in "''${IMAGES[@]}"; do
        build_one "$img"
      done
    fi
''
