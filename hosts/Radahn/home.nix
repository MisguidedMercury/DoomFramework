# Radahn: your apps and personal settings.
# Turn an app on or off by changing true or false, then run `update`.
{
  doom.home = {
    ###################################################################
    # Look and window managers
    ###################################################################
    environment = {
      xdg.enable = true; # default apps and the usual folders
      fonts.enable = true;
    };

    desktop = {
      # Used by the shortcuts in every window manager. Turn the apps on below.
      apps = {
        terminal = "konsole";
        browser = "firefox";
        fileManager = "dolphin";
        editor = "kate";
      };

      # Which bar each window manager shows: "noctalia", "waybar" or "none".
      # Switch while logged in with `doom-shell switch`.
      bars = {
        hyprland = "noctalia";
        niri = "noctalia";
        sway = "noctalia";
        mango = "noctalia";
        river = "noctalia";
        qtile = "waybar";
      };

      waybar.style = "jak-catppuccin"; # the others are in configs/home/waybar/styles
      hyprland.animations = "ml4w-classic"; # the others are in configs/home/hyprland/animations

      # One look for all apps.
      theme.wallpaper = ../../wallpapers/Rainnight.jpg;
      theme.colors = ../../configs/home/theme/rainnight.yaml; # or a name such as "catppuccin-mocha"
      theme.enable = false; # KDE has its own themes in System Settings
      clipboard.enable = true; # clipboard history in every desktop
    };

    apps = {
      # AI
      ai = {
        agents = {
          antigravity.enable = true; # Antigravity desktop IDE
          antigravity_cli.enable = true; # Antigravity CLI (`agy`)
          claude_code.enable = false; # Claude Code
        };
        infra = {
          mcp.enable = true; # shared tool servers for AI agents
        };
      };

      # Development
      development = {
        editors = {
          kate = {
            enable = true; # Kate editor (default)
            defaultFor = true;
          };
          neovim = {
            enable = true; # plain Neovim first; remove `useNixvim = false` to switch to Nixvim
            useNixvim = false;
          };
          zed.enable = false; # Zed editor
        };
        langs = {
          bash.enable = true; # language tools (River shell config)
          cpp.enable = false; # language tools
          go.enable = false; # language tools
          hyprlang.enable = true; # Hyprland config LSP (hyprls)
          java.enable = false; # language tools
          js.enable = false; # language tools for JavaScript and TypeScript
          latex.enable = false; # language tools
          lua.enable = true; # language tools (Hyprland Lua config)
          markdown.enable = false; # language tools
          nginx.enable = false; # language tools
          nix.enable = true; # language tools for editing this configuration
          python.enable = true; # language tools (Qtile config, ty LSP + ruff)
          rust.enable = true; # rustup and GCC (run `rustup default stable` once)
          swift.enable = true; # Swift compiler and language server
          toml.enable = false; # language tools
          yaml.enable = false; # language tools
        };
        tools = {
          dbeaver.enable = false; # database browser
          git.enable = true; # Git and `gh`
          lazygit.enable = false; # Git in a terminal window
        };
      };

      # Games
      gaming = {
        launchers = {
          gamemode.enable = false; # speeds up games while they run
        };
        tools = {
          protonplus.enable = true; # extra Proton versions for Steam
        };
      };

      # Internet and network
      network = {
        browsers = {
          chrome.enable = false; # Google Chrome
          firefox.enable = true; # Firefox
          firefox.defaultFor = true;
          ladybird.enable = false; # Ladybird (early test version)
          tor.enable = false; # Tor Browser
          zen.enable = false; # Zen
        };
        chat = {
          discord.enable = true; # Discord
          equibop.enable = false; # Discord with plugins
          teams.enable = false; # Microsoft Teams
          telegram.enable = false; # Telegram
          tut.enable = false; # Mastodon in the terminal
          whatsapp.enable = false; # Whatsapp
        };
        remote = {
          dnsutils.enable = false; # dig and nslookup
          eduvpn.enable = false; # university VPN
          gnome_network_displays.enable = false; # cast the screen to a TV
          iperf.enable = false; # network speed between two machines
          kde_connect.enable = false; # pair your phone
          mappers.enable = false; # network scanners (nmap and others)
          openssl.enable = false; # certificates and keys
          remmina.enable = false; # remote desktop
          speedtest.enable = true; # `speedtest` by Ookla
        };
        transfer = {
          aria2.enable = false; # downloads
          gnome_torrents.enable = false; # torrents
          parabolic.enable = false; # video downloads
          slskd.enable = false; # Soulseek
          streamrip.enable = false; # music downloads
        };
      };

      # Music and video
      media = {
        audio = {
          audiobookshelf.enable = false; # audiobooks
          pwvucontrol.enable = false; # volume for each app
          spotify.enable = false; # Spotify
        };
        video = {
          anime.enable = false; # ani-cli
          kdenlive.enable = false; # video editor
          netflix.enable = false; # Netflix
          obs.enable = false; # recording and streaming
        };
      };

      # Office and reading
      office = {
        docs = {
          gnome_markdown.enable = false; # Markdown editor
          libreoffice.enable = false; # LibreOffice
          marktext.enable = false; # Markdown editor
          obsidian.enable = false; # Obsidian notes
          rnote.enable = false; # handwriting
          todoist.enable = false; # to-do lists
        };
        readers = {
          calibre.enable = false; # e-book library
          foliate.enable = false; # e-book reader
          gnome_document_viewer.enable = false; # PDF viewer
          sioyek.enable = false; # PDF viewer for papers
          zathura.enable = false; # PDF viewer with keyboard control
          zlibrary.enable = false; # Z-Library
        };
        tools = {
          autofirma.enable = false; # Spanish digital signatures
          bento_pdf.enable = false; # PDF tools
          ghostscript.enable = false; # PDF and PostScript tools
          gnome_pomodoro.enable = false; # work timer
          mermaid.enable = false; # diagrams from text
          pandoc.enable = false; # document converter
          stirling.enable = false; # PDF tools
          zotero.enable = false; # references (blocked by NixOS while Zotero uses an outdated Firefox)
        };
      };

      # Pictures
      graphics = {
        raster = {
          sly.enable = false; # image editor
        };
        viewers = {
          gnome_image_viewer.enable = false; # image viewer
        };
      };

      # Science and engineering
      science = {
        diagrams = {
          drawio.enable = false; # diagrams
        };
        electronics = {
          kicad.enable = false; # circuit boards
        };
        gis = {
          qgis.enable = false; # maps
        };
        math = {
          octave.enable = false; # like MATLAB
        };
      };

      # Settings and security
      settings = {
        desktop = {
          nwg_look.enable = false; # GTK theme settings
          tapes.enable = false; # dotfile switcher
        };
        security = {
          gnome_seahorse.enable = false; # passwords and keys
          onepassword.enable = false; # 1Password at login
          sops.enable = false; # encrypted secrets for your user
          vulnix.enable = false; # checks packages for known security problems
        };
      };

      # Small tools
      utility = {
        accessories = {
          gnome_typing.enable = false; # typing practice
        };
      };

      # System tools
      system = {
        core = {
          bluetooth.enable = false; # Bluetooth in the terminal
          sqlite.enable = false; # SQLite
          usbutils.enable = false; # lsusb
          zip.enable = true; # zip, unzip, unrar, 7-Zip
        };
        desktop = {
          dolphin = {
            enable = true; # file manager (default)
            defaultFor = true;
          };
          gnome_file_roller.enable = false; # opens archives
          gnome_files.enable = false; # file manager
          gnome_system_monitor.enable = false; # system monitor
          isoimagewriter.enable = true; # writes ISO files to USB drives (KDE)
          popsicle.enable = false; # writes ISO files to USB drives
          thunar.enable = false; # file manager
        };
        shell = {
          alacritty.enable = false; # terminal
          bat.enable = true; # better `cat`
          btop.enable = false; # system monitor
          curl.enable = false; # Curl
          eza.enable = true; # better `ls`
          fastfetch.enable = true; # summary of the machine
          file.enable = false; # File
          fzf.enable = true; # fuzzy search (Ctrl+R for history)
          glow.enable = false; # reads Markdown
          jq.enable = false; # reads JSON
          kitty.enable = false; # terminal
          konsole = {
            enable = true; # terminal (default)
            defaultFor = true;
          };
          pay_respects.enable = false; # suggests fixes for mistyped commands
          pdfgrep.enable = false; # searches in PDF files
          ripgrep.enable = true; # fast text search (`rg`)
          secret_tool.enable = false; # password storage from scripts
          starship.enable = true; # the prompt
          tmux.enable = false; # several terminals in one window
          tree.enable = false; # Tree
          wget.enable = false; # Wget
          zsh.enable = true; # the shell, with your aliases
        };
        virtualization = {
          distrobox.enable = false; # other Linux systems in containers
          docker.enable = false; # Docker tools
          kontainer.enable = false; # container interface
          virt_manager.enable = false; # virtual machine manager
        };
      };
    };
  };
}
