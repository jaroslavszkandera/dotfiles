{lib, ...}: {
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = false;
      upgrade = false;
      cleanup = "uninstall"; # none/uninstall/zap
    };

    taps = [
      "jurplel/tap"
    ];

    casks = [
      # general
      "ghostty"
      "skim"
      "zen"
      "google-chrome"
      "anki"
      "obsidian"
      "localsend"
      "grammarly-desktop"

      # macos
      "contexts"
      "glide"
      "jurplel/tap/instant-space-switcher"
      "karabiner-elements"
      "linearmouse"

      # communication
      "slack"
      "telegram"
      "linear"

      # media
      "spotify"
    ];

    brews = [
      # non-casks are managed by nix
    ];
  };

  environment.systemPath = lib.mkOrder 1300 ["/opt/homebrew/bin" "/opt/homebrew/sbin"];
  environment.variables = {
    HOMEBREW_PREFIX = "/opt/homebrew";
    HOMEBREW_NO_ANALYTICS = "1";
    HOMEBREW_NO_ENV_HINTS = "1";
  };
}
