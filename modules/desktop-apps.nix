# GUI applications (default file-type wiring lives in default-apps.nix).
{ inputs, ... }:
{
  flake.modules.homeManager.desktop-apps = { pkgs, ... }: {
    home.packages = with pkgs; [
      # GUI Apps
      spotify
      # Pin to Electron 43 (Obsidian 1.15.1's upstream version); Electron 45 breaks
      # the built-in PDF viewer (details.frame is undefined in onBeforeRequest).
      (obsidian.override { electron = electron_43; })
      inputs.lecture-transcriber.packages.${pkgs.stdenv.hostPlatform.system}.default
      inputs.lecture-transcriber.packages.${pkgs.stdenv.hostPlatform.system}.cli

      # Basic Desktop Utilities
      snapshot # Camera
      imv # Image viewer
      mpv # Video player
      gnome-calculator # Calculator
      libreoffice # Office suite
      kooha # Screen recorder

      # GNOME Keyring GUI Manager (Optional, but highly recommended)
      seahorse
      libsecret

      # WeBeep Sync (Wrapped with the modern Chromium flag)
      (symlinkJoin {
        name = "webeep-sync-keyring";
        paths = [ webeep-sync ];
        buildInputs = [ makeWrapper ];
        postBuild = ''
          wrapProgram $out/bin/webeep-sync \
            --add-flags "--password-store=gnome-libsecret"
        '';
      })
    ];
  };
}
