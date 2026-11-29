# Impermanence: what survives the ephemeral-root wipe (see
# ephemeral-root.nix). /home lives on the wiped @ subvolume too, so user
# state must be listed here — anything not listed dies at reboot.
{ inputs, ... }:

{
  flake.modules.nixos.persistence = {
    imports = [ inputs.impermanence.nixosModules.impermanence ];

    environment.persistence."/persist" = {
      hideMounts = true;

      directories = [
        "/var/log"
        "/var/lib/bluetooth"
        # systemd-rfkill's saved soft-block state per device. Without this,
        # every reboot loses the "unblocked" state and the hci0 USB
        # controller comes back up rfkill soft-blocked (this hardware's
        # default), leaving Bluetooth powered off until manually unblocked.
        "/var/lib/systemd/rfkill"
        "/var/lib/nixos"
        "/var/lib/systemd/coredump"
        "/var/lib/docker" # Docker images/volumes otherwise vanish on reboot
        "/etc/NetworkManager/system-connections"
      ];

      files = [
        "/etc/machine-id"
        "/etc/ly/save.txt" # Ly login screen: remembers the last logged-in user
      ];

      users.domdegi = {
        directories = [
          # Standard folders
          "Documents"
          "Downloads"
          "Pictures"
          "Music"
          "Videos"
          "projects"

          ".vscode"

          # Security
          ".ssh"
          ".gnupg"
          ".local/share/keyrings"
          ".step"

          # Claude Code (login token, settings, session history)
          ".claude"

          # Antigravity IDE: user data/login, extensions, agent state (~/.gemini)
          ".config/Antigravity IDE"
          ".antigravity-ide"
          ".gemini"

          # Application State
          ".config/mozilla"
          ".config/spotify"
          ".config/obsidian"
          ".config/Code"
          ".config/noctalia"
          ".config/dconf"
          ".config/webeep-sync"
          ".config/pulse" # PulseAudio/PipeWire auth cookie
          ".config/gh" # GitHub CLI auth (hosts.yml)
          ".config/remmina" # Remmina RDP preferences
          ".local/share/remmina" # Remmina saved VM profiles
          ".local/share/Trascrittore" # Trascrivi Lezioni cache, quota & preferences

          ".cache/noctalia"
          ".cache/spotify"

          # Noctalia v5 keeps runtime state (lockscreen widgets, palettes,
          # plugins) here; without persistence it re-runs first-time init
          # on every boot, which crashes the current build.
          ".local/state/noctalia"

          # WirePlumber remembers default sink/source, per-device volumes and
          # the last-used bluetooth profile here — without it every reboot
          # forgets which audio device/profile you last used.
          ".local/state/wireplumber"

          # Desktop entries created at runtime (e.g. Claude Code URL handler)
          ".local/share/applications"

          # Development / Terminal
          ".local/share/fish"
          ".local/share/direnv"
          ".local/share/zed" # Zed extensions + language servers it downloads
          ".local/share/zoxide"

          # R/Julia (packages come from each project's devshell; these hold
          # the Julia depot and RStudio settings/recent projects)
          ".julia"
          ".config/rstudio"
          ".local/share/rstudio"

          # Theming
          ".icons"
          ".local/share/icons"
        ];
        files = [
          ".face"
          ".bash_history"
          ".claude.json" # Claude Code main config/auth file
        ];
      };
    };
  };
}
