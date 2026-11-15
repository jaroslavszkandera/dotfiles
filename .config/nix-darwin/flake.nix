{
  description = "Nix-darwin system flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = inputs @ {
    self,
    nix-darwin,
    nixpkgs,
  }: let
    configuration = {pkgs, ...}: {
      system.primaryUser = "jarda";
      # Allow unfree packages
      nixpkgs.config.allowUnfree = true;

      # List packages installed in system profile. To search by name, run:
      # $ nix-env -qaP | grep wget
      environment.systemPackages = with pkgs; [
        # cmd line tools
        coreutils
        findutils
        htop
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
        # ai
        claude-code
        # antigravity from gemini
      ];

      system.defaults = {
        finder.AppleShowAllExtensions = true;
        finder.FXPreferredViewStyle = "clmv";
        finder.NewWindowTarget = "Recents";
        finder.ShowPathbar = true;
        finder._FXShowPosixPathInTitle = true;
        loginwindow.LoginwindowText = "jaroslav.szkandera@maptiler.com";
        screencapture.location = "~/Pictures/screenshots";
        screensaver.askForPasswordDelay = 0;
        menuExtraClock.Show24Hour = true;
        universalaccess.reduceMotion = true;
        universalaccess.reduceTransparency = true;

        # keyboard
        NSGlobalDomain.InitialKeyRepeat = 20;
        NSGlobalDomain.KeyRepeat = 4;
        # windows
        NSGlobalDomain.NSAutomaticWindowAnimationsEnabled = false;
        NSGlobalDomain.NSScrollAnimationEnabled = false;
        NSGlobalDomain.NSWindowResizeTime = 0.001;
        WindowManager.EnableTiledWindowMargins = false;
        # mouse
        trackpad.Clicking = true;
        NSGlobalDomain."com.apple.mouse.tapBehavior" = 1;
      };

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

      system.defaults.dock = {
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

      # The platform the configuration will be used on.
      nixpkgs.hostPlatform = "aarch64-darwin";

      programs.zsh = {
        enable = true;
        enableFastSyntaxHighlighting = true;
      };
    };
  in {
    # Build darwin flake using:
    # $ darwin-rebuild build --flake .
    darwinConfigurations."Jarda-MacBook-Air" = nix-darwin.lib.darwinSystem {
      modules = [configuration];
    };
  };
}
