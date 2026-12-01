# Nix daemon settings, garbage collection, and nixpkgs policy.
{
  flake.modules.nixos.nix = { pkgs, ... }: {
    # Allow proprietary software (Nvidia drivers, Spotify, VSCode)
    nixpkgs.config.allowUnfree = true;

    # Nicer rebuild UX: `nh os switch` builds, shows an nvd package diff,
    # then activates — no need to pass the flake path every time.
    programs.nh = {
      enable = true;
      flake = "/persist/nixos-configs";
    };
    environment.systemPackages = [ pkgs.nvd ];

    nix.gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 7d";
    };

    nix.optimise = {
      automatic = true;
      dates = [ "weekly" ];
    };

    nix.settings = {
      # Synchronous store deduplication slows down every rebuild (especially
      # on btrfs with large file trees like TeX Live / icon themes); handled
      # weekly in the background via nix.optimise instead.
      auto-optimise-store = false;
      experimental-features = [
        "nix-command"
        "flakes"
      ];

      # Speed up binary cache downloads (default buffer is 1 MiB).
      download-buffer-size = 536870912; # 512 MiB
      http-connections = 50;
      max-substitution-jobs = 32;

      # Binary cache for Noctalia Shell (avoids local C++/meson rebuilds).
      extra-substituters = [ "https://noctalia.cachix.org" ];
      extra-trusted-public-keys = [
        "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
      ];
    };

    system.autoUpgrade = {
      enable = false;
      dates = "02:00";
      randomizedDelaySec = "45min";
      operation = "boot";
      channel = "https://nixos.org/channels/nixos-unstable";
    };
  };
}
