# The manual as an e-book:
#   nix build .#manual && cp result doomframework-manual.epub
{
  lib,
  imagemagick,
  inter,
  pandoc,
  runCommand,
}:
runCommand "doomframework-manual.epub" {
  nativeBuildInputs = [imagemagick pandoc];
  manual = lib.cleanSource ../docs/manual;
  wallpaper = ../wallpapers/Rainnight.jpg;
  font = "${inter}/share/fonts/truetype/InterVariable.ttf";
} ''
  export HOME=$TMPDIR
  # Number the chapters after their files, and leave out the marks for tests.
  for file in "$manual"/[0-9]*.md; do
    name="$(basename "$file")"
    number="$((10#''${name%%-*}))"
    sed -e '/^<!-- test:.* -->$/d' -e "1s/^# /# $number. /" "$file" > "$name"
  done

  magick "$wallpaper" -resize 1600x2400^ -gravity center -extent 1600x2400 \
    -fill '#0b1744' -colorize 45 -font "$font" -fill white -gravity northwest \
    -pointsize 190 -annotate +130+300 'Doom\nFramework' \
    -pointsize 66 -annotate +140+800 'The manual' \
    -pointsize 50 -annotate +140+2140 'NixOS, your desktops\nand your homelab' \
    -quality 88 cover.jpg

  pandoc [0-9]*.md --from markdown+task_lists-tex_math_dollars-raw_tex --to epub3 \
    --metadata title='The DoomFramework manual' --metadata lang=en \
    --toc --toc-depth=2 --split-level=1 \
    --css "$manual/style/epub.css" --epub-cover-image=cover.jpg \
    --output "$out"
''
