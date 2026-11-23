# PoliMi DEIB VPN (GlobalProtect SAML via openconnect + gp-saml-gui) and
# Remote Desktop (Remmina) for accessing the DEIB Vivado VM (10.79.6.135).
# Helpers: `deib-vpn` (pass `--portal` if gateway mode needs portal redirect),
# `deib-rdp` (opens Remmina RDP to the VM).
{
  flake.modules.nixos.deib-vm = { pkgs, ... }: {
    # openconnect must be in system PATH because `gp-saml-gui -S` invokes
    # `sudo openconnect`, which resets PATH and excludes Home Manager profiles.
    environment.systemPackages = with pkgs; [
      openconnect
    ];
  };

  flake.modules.homeManager.deib-vm = { pkgs, ... }:
    let
      deib-vpn = pkgs.writeShellApplication {
        name = "deib-vpn";
        runtimeInputs = [ pkgs.gp-saml-gui ];
        text = ''
          portal="gp-deib-saml.vpn.polimi.it"
          args=(-S --gateway "$portal")
          if [[ "''${1:-}" == "--portal" ]]; then
            shift
            args=(-S "$portal")
          fi
          exec gp-saml-gui "''${args[@]}" "$@"
        '';
      };

      deib-rdp = pkgs.writeShellApplication {
        name = "deib-rdp";
        runtimeInputs = [ pkgs.remmina ];
        text = ''
          exec remmina -c "rdp://domenico.degiorgio@10.79.6.135" "$@"
        '';
      };
    in
    {
      home.packages = [
        pkgs.gp-saml-gui
        pkgs.remmina
        deib-vpn
        deib-rdp
      ];
    };
}
