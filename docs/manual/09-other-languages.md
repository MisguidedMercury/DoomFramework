# The other languages

Nix describes your system, but the programs in it speak their own languages. You don't need to master them. You need to recognize them, know where they are used, and change things without fear.

| Language | Where it is used here |
| --- | --- |
| Shell (Bash) | Scripts such as `doom-session`, River's settings, the installer |
| JSON | What is on the Waybar, and data that programs exchange |
| CSS | How Waybar and the notifications look |
| Lua | Hyprland, Neovim |
| Python | Qtile, the weather on the bar |
| QML | The pop-ups made with Quickshell |
| KDL | Niri |
| YAML | Color schemes, secrets, containers |
| TOML | Noctalia, Starship, many small tools |
| Markdown | This book and all documentation |

## Shell

A shell script is a list of commands, the same ones you type in a terminal.

```sh
name="Radahn"                    # no spaces around the =
echo "Hello, $name"              # $ reads the value

if [ -f flake.nix ]; then        # does this file exist?
  echo "found it"
else
  echo "not here"
fi

for file in *.nix; do            # for each matching file
  echo "$file"
done

ls | wc -l                       # give the output of one command to the next
nix flake update && nh os boot   # the second only runs if the first worked
echo "text" > file.txt           # write to a file (replaces it)
echo "more" >> file.txt          # add to a file
```

Put `"$name"` in quotes every time. Without them, a file name with a space becomes two names. This is the most common mistake in shell scripts.

In this folder, write scripts with `pkgs.writeShellApplication`. It checks the script for mistakes when it builds, and makes sure the programs it needs are there:

<!-- test:home -->
```nix
{pkgs, ...}: {
  home.packages = [
    (pkgs.writeShellApplication {
      name = "backup-notes";
      runtimeInputs = [pkgs.rsync];
      text = ''
        rsync -a "$HOME/Documents/notes/" "$HOME/Backup/notes/"
        echo "Notes saved at $(date +%H:%M)"
      '';
    })
  ];
}
```

After `update`, `backup-notes` is a command.

To learn more: `man bash`, `tldr <command>`, and <https://www.shellcheck.net>, which explains mistakes.

## JSON

JSON is only data: sets, lists, text, numbers, `true` and `false`.

```json
{
  "position": "top",
  "height": 32,
  "modules-left": ["clock", "tray"]
}
```

It is strict. Names need double quotes, items need commas, and there is no comma after the last one. You rarely write it here, because Nix does: `builtins.toJSON` turns a Nix set into JSON. Compare the Waybar styles in `configs/home/waybar/styles`, which are JSON written as Nix.

## CSS

CSS says how things look. A rule has a selector (which things) and properties (what about them):

```css
#clock {
  color: #b2ecf8;
  background: #17275f;
  border-radius: 10px;
  padding: 0px 12px;        /* top and bottom, then left and right */
}

#workspaces button.active {
  font-weight: bold;
}
```

- `#clock` is the thing with that name. In Waybar every module has one: `clock` becomes `#clock`, `custom/startmenu` becomes `#custom-startmenu`.
- `.active` is a state.
- `margin` is the space outside an element, `padding` the space inside.

Try it: copy a Waybar style as in chapter 5, change one color, run `update`, and look at the bar.

## Lua

Lua is small and easy to read. Hyprland uses it for its settings.

```lua
local gap = 10                 -- a local name, and a comment

if gap > 5 then
  print("roomy")
end

for _, name in ipairs({ "one", "two" }) do
  print(name)
end

local function double(x)
  return x * 2
end

local settings = {             -- a table: both list and set
  general = {
    gaps_in = 5,
    border_size = 2,
  },
}
```

Compared to Nix: names and values use `=` too, but items are separated with commas, and blocks close with `end`.

Your files are in `configs/home/hyprland/lua`. The easiest one to start with is `settings.lua`. Check a change without logging out:

```sh
update
hyprctl reload
hyprctl configerrors
```

For a small addition, use the option instead:

<!-- test:home-doom -->
```nix
desktop.hyprland.extraConfig = ''
  hl.config({ general = { gaps_in = 3 } })
'';
```

## Python

Python uses indentation where other languages use brackets. Four spaces deeper means "inside".

```python
name = "Radahn"

if name == "Radahn":
    print(f"Hello, {name}")       # f"..." puts values into text

for number in range(1, 4):        # 1, 2, 3
    print(number)

def double(x):
    return x * 2

keys = ["a", "b"]                 # a list
colors = {"text": "#b2ecf8"}      # a dictionary
```

Your Qtile settings are in `configs/home/qtile/config.py`. A shortcut there looks like this:

```python
Key([mod], "q", lazy.window.kill(), desc="Close window"),
```

Read it as: hold `mod`, press `q`, close the window. To add a layout, add a line to the `layouts` list, such as `layout.Spiral(**look)`. All of them are at <https://docs.qtile.org>.

Check a change before you load it:

```sh
qtile check
```

Then press Super+Ctrl+R.

## QML

QML describes windows and what is in them. Quickshell uses it for the pop-ups in `packages/scripts` and `configs/home/quickshell`.

```qml
Rectangle {
  width: 200
  height: 50
  color: "#17275f"

  Text {
    anchors.centerIn: parent
    text: "Hello"
    color: "white"
  }

  MouseArea {
    anchors.fill: parent
    onClicked: Qt.quit()
  }
}
```

Things sit inside other things. A property such as `color` can also be a calculation, and then it changes by itself when its inputs change. Begin by changing colors and sizes in an existing file.

## KDL, YAML and TOML

Three more ways to write settings. You can tell them apart at a glance:

```text
KDL (Niri)             layout {
                         gaps 10
                       }

YAML (colors)          palette:
                         base00: "#0b1744"
                       items:
                         - one
                         - two

TOML (Noctalia)        [bar.main]
                       position = "top"
```

In YAML the indentation matters, and it must be spaces, never tabs.

## Markdown

Plain text with a few signs. All documentation here is written in it.

````text
# Big heading
## Smaller heading

A paragraph with **bold**, `code` and a [link](https://nixos.org).

- a list
- of things

1. a numbered
2. list
````
