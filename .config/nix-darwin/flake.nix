{
  description = "Nix-darwin system flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    nix-index-database.url = "github:nix-community/nix-index-database";
    nix-index-database.inputs.nixpkgs.follows = "nixpkgs";
    direnv-instant.url = "github:Mic92/direnv-instant";
    direnv-instant.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = inputs @ {
    self,
    nix-darwin,
    nixpkgs,
    nix-index-database,
    direnv-instant,
  }: let
    configuration = {
      pkgs,
      config,
      ...
    }: {
      system.primaryUser = "jarda";
      environment.variables.NH_FLAKE = "/Users/${config.system.primaryUser}/.config/nix-darwin";
      nixpkgs.config.allowUnfree = true; # Allow unfree packages

      environment.systemPackages = with pkgs; [
        # tools
        coreutils
        findutils
        htop
        btop
        bat
        tldr
        neovim
        tmux
        starship
        lf
        fzf
        fd
        ripgrep
        yt-dlp
        yadm
        git
        openssh
        rsync
        curl
        wget
        less
        watch
        jq
        yq-go
        delta
        imagemagick
        mpv
        ffmpeg
        lbzip2
        ## lf previews
        libarchive
        exiftool
        mediainfo
        ## raycast

        # lang
        ## lua
        lua
        luarocks
        ## go
        go
        ## rust
        rustup
        ## typescript
        nodejs
        ## php
        php
        phpPackages.composer
        ## julia
        julia-bin
        ## java
        jdk25
        (maven.override {jdk_headless = jdk25;})
        ## tex/latex
        tectonic
        ## ansible
        ansible

        # neovim plugins
        lazygit
        prettier
        tex-fmt
        tree-sitter
        ghostscript
        mermaid-cli
        ansible-lint
        pmd

        # nix
        nh
        direnv-instant.packages.${pkgs.stdenv.hostPlatform.system}.default

        # ai
        claude-code
        antigravity-cli
      ];

      fonts.packages = with pkgs; [
        roboto-mono
        nerd-fonts.meslo-lg
        hack-font
      ];

      programs.direnv = {
        enable = true;
        nix-direnv.enable = true;
        # hooked via direnv-instant in ~/.config/zsh/.zshrc instead
        enableZshIntegration = false;
      };
      environment.variables.DIRENV_CONFIG = "/etc/direnv";

      system.defaults = {
        finder = {
          AppleShowAllFiles = true;
          AppleShowAllExtensions = true;
          FXPreferredViewStyle = "clmv";
          NewWindowTarget = "Home";
          ShowPathbar = true;
          _FXShowPosixPathInTitle = true;
          _FXSortFoldersFirst = true;
        };

        dock = {
          autohide = true;
          mru-spaces = false;
          autohide-delay = 0.0;
          autohide-time-modifier = 0.0;
          expose-animation-duration = 0.1;
          launchanim = false;
          show-recents = false;
          tilesize = 54;
          mineffect = "scale";
        };

        NSGlobalDomain = {
          # keyboard
          InitialKeyRepeat = 15;
          KeyRepeat = 2;
          # mouse
          "com.apple.mouse.tapBehavior" = 1;
          # windows
          NSAutomaticWindowAnimationsEnabled = false;
          NSScrollAnimationEnabled = false;
          NSWindowResizeTime = 0.001;
        };

        CustomUserPreferences."com.apple.desktopservices" = {
          DSDontWriteNetworkStores = true;
          DSDontWriteUSBStores = true;
        };
        CustomUserPreferences."com.apple.AdLib".allowApplePersonalizedAdvertising = false;

        trackpad.Clicking = true;
        WindowManager.EnableTiledWindowMargins = false;
        loginwindow.LoginwindowText = "jaroslav.szkandera@maptiler.com";
        screencapture.location = "~/Pictures/screenshots";
        screensaver.askForPasswordDelay = 0;
        menuExtraClock.Show24Hour = true;
        universalaccess.reduceMotion = true;
        universalaccess.reduceTransparency = true;
      };

      system.startup.chime = false;

      # Necessary for using flakes on this system.
      nix.settings.experimental-features = "nix-command flakes";

      # garbage collector
      nix.gc = {
        automatic = true;
        options = "--delete-older-than 14d";
      };
      nix.optimise.automatic = true;

      # Set Git commit hash for darwin-version.
      # TODO: for yadm?
      # system.configurationRevision = self.rev or self.dirtyRev or null;

      # Used for backwards compatibility, please read the changelog before changing.
      # $ darwin-rebuild changelog
      system.stateVersion = 6;

      networking.applicationFirewall = {
        enable = true;
        enableStealthMode = true;
      };

      security.pam.services.sudo_local = {
        touchIdAuth = true;
        reattach = true;
      };

      # The platform the configuration will be used on.
      nixpkgs.hostPlatform = "aarch64-darwin";

      # comma: run any package without installing it
      programs.nix-index-database.comma.enable = true;

      programs.zsh = {
        enable = true;
        enableFastSyntaxHighlighting = true;
      };
    };
  in {
    # Build darwin flake using:
    # $ darwin-rebuild build --flake .
    darwinConfigurations."Jarda-MacBook-Air" = nix-darwin.lib.darwinSystem {
      modules = [
        configuration
        ./homebrew.nix
        nix-index-database.darwinModules.nix-index
      ];
    };
  };
}
