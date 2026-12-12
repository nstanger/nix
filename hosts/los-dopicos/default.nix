{
    inputs,
    lib,
    paths,
    pkgs,
    username,
    ...
}:
let
    inherit (lib.my) processHomeFiles mkConfigFile;
    inherit (lib.path) append;
    inherit (paths) configs-path defaults-path home-manager-path homebrew-path;
in {
    users.users."${username}" = {
        home = "/Users/${username}";
        shell = pkgs.zsh;
        openssh.authorizedKeys.keyFiles = [
            # ./ssh/home_laptop.pub
        ];
    };
   
    environment.systemPath = [
        "/opt/homebrew/bin"
        "/opt/homebrew/sbin"
    ];

    # enable Touch ID for sudo in terminal
    # (but also see targets.darwin.defaults below for additional hackery)
    security.pam.services.sudo_local.touchIdAuth = true;

    nix-homebrew = {
        # user owning the homebrew prefix
        user = username;
        # apple silicon only: also install homebrew under the default intel prefix for rosetta 2
        enableRosetta = false;
        # automatically migrate existing homebrew installations - once only?
        autoMigrate = false;
    };

    # Los Dopicos uses the Lix installer.
    nix = {
        enable = true;
        # optimise.automatic = true;
        settings = {
            bash-prompt-prefix = "(nix:$name)\\040";
            build-users-group = "nixbld";
            experimental-features = [ "nix-command" "flakes" "auto-allocate-uids" ];
            extra-nix-path = "nixpkgs=flake:nixpkgs";
        };
    };

    # Match the macOS nixbld group GID created by Lix
    ids.gids.nixbld = 350;

    homebrew = {
        brews = import (append homebrew-path "homebrew-brews-common.nix") ++ [
        ];
        casks = import (append homebrew-path "homebrew-casks-common.nix") ++ [
            # "apparency"
            # "arq"
            # "carbon-copy-cloner"
            # "diffusionbee"
            "discord"
            "docker-desktop"
            # "dropbox" # settings in cloud
            "ears"
            "font-noto-color-emoji"
            "font-noto-sans-arabic"
            "font-noto-sans-sc"
            # "scansnap-home" # not configured
            # "hugin" # no config; DEPRECATED in Homebrew 2025-11-10 (very old version: 2019)
            # "iina"
            # "makemkv" # minimal config; DEPRECATED in Homebrew 2026-09-01 (old version: 1.17)
            # "moneydance" # minimal config
            # "mongodb-compass" # minimal config
            # "monitorcontrol"
            "onedrive"
            "plexamp"
            # "ransomwhere"
            # "spamsieve"
            "steam" # settings in cloud
            # "transcribe" # no config
            "utm"
            "unicodechecker" # no config
            "uninstallpkg" # no config
            # "vuescan" # no config
            # "warp"
            # "zed" # basic text editor for now # minimal config
        ];
        masApps = import (append homebrew-path "mas-apps-common.nix") // {
            # "Apple Configurator" = 1037126344; # not configured
            "eduVPN client" = 1317704208;
            # "Final Cut Pro" = 424389933; # not configured
            # Mactracker = 430255202;
            "Logic Pro" = 634148309; # not configured
            "Pixelmator Pro" = 1289583905; # not configured
            # "Sim Daltonism" = 693112260;
            # "Slack for Desktop" = 803453959; # not configured
            "Sweet Home 3D" = 669289700;
            # "WhatsApp Messenger" = 310633997;
            "Windows App" = 1295203466;
        };
    };

    system.defaults = {
        trackpad = {
            Clicking = false;
            Dragging = false;
        };
        NSGlobalDomain = {
            # enable natural scrolling direction
            "com.apple.swipescrolldirection" = true;
            # disable tap to click - it changes the setting but doesn't seem to activate
            "com.apple.mouse.tapBehavior" = null;
        };
    };

    home-manager.users."${username}" = {
        imports = [
            home-manager-path
        ];
        home = {
            homeDirectory = "/Users/${username}";
            file = processHomeFiles {
                "previewtemplate.tex" = mkConfigFile (append configs-path "bibdesk") "Library/Application Support/BibDesk";
            };
            packages = with pkgs; import (append home-manager-path "packages-common.nix") pkgs ++ [
                # SOFTWARE
                # android-tools
                macpm # Apple Silicon only
                # whisper-cpp
                tart
                tvnamer #TESTING
                typst
                wakeonlan

                # FONTS
            ];
        };
        programs.taskwarrior.extraConfig = builtins.concatStringsSep "\n" [
            "context=home"
        ];
        programs.zsh.shellAliases = import (append configs-path "zsh/aliases-common.nix") pkgs // {
        };
        targets.darwin = {
            defaults = {
                NSGlobalDomain = {
                    "com.apple.sound.beep.sound" = "/Users/${username}/Library/Sounds/Eyuuurh.aiff";
                };
                # switch off all the infuriating Multitouch Mouse gestures
                "com.apple.AppleMultitouchMouse" = {
                    # This is currently disabled by Scroll but it probably just
                    # sets this anyway!
                    # MouseHorizontalScroll = 0;
                    MouseOneFingerDoubleTapGesture = 0;
                    MouseTwoFingerDoubleTapGesture = 0;
                    MouseTwoFingerHorizSwipeGesture = 0;
                };
                # "com.bombich.ccc" = import (append defaults-path "carbon-copy-cloner.nix");
                "com.clickontyler.Ears" = import (append defaults-path "ears.nix");
                # "com.colliderli.iina" = import (append defaults-path "iina.nix");
                # "com.mactrackerapp.Mactracker" = import (append defaults-path "mactracker.nix");
                "com.michelf.sim-daltonism" = import (append defaults-path "sim-daltonism.nix");
                "com.microsoft.OneDrive" = import (append defaults-path "onedrive.nix");
                "com.utmapp.UTM" = import (append defaults-path "utm.nix");
                # "dev.warp.Warp-Stable" = import (append defaults-path "warp.nix");
                # "me.guillaumeb.MonitorControl" = import (append defaults-path "monitorcontrol.nix");
                "net.whatsapp.WhatsApp" = import (append defaults-path "whatsapp.nix");
                "org.clindberg.ManOpen" = import (append defaults-path "manopen.nix") username;
                "org.cups.PrintingPrefs".UseLastPrinter = 0;
            };
        };
    };
}
