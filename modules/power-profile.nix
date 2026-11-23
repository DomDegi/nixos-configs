# Windows-style Energy Saver via TLP + tlp-pd, completely independent of
# Lenovo's hardware Fn+Q modes (`platform_profile` is left untouched).
#
# Switches automatically when the charger is plugged/unplugged:
#   - AC  -> Energy Saver OFF (`balance_performance` EPP, CPU boost on)
#   - BAT -> Energy Saver ON  (`power` EPP, CPU boost off, Wi-Fi/audio/PCIe
#             power saving)
# Manual override anytime without sudo (polkit allow_active=yes):
#   `power-save on | off | toggle | status`
#
# Caveats for this Lenovo Legion 5:
# - `PLATFORM_PROFILE_ON_{AC,BAT,SAV}` are explicitly set to `""` to override
#   TLP's defaults.conf so TLP never touches `/sys/firmware/acpi/platform_profile`
#   and `Fn+Q` stays 100% independent.
# - `services.dbus.packages` must include `pkgs.tlp-pd` so dbus loads its
#   system-bus policy/service files (nixpkgs' tlp.nix currently omits it).
# - TLP disables `systemd-rfkill`, so `DEVICES_TO_ENABLE_ON_STARTUP` explicitly
#   unblocks `bluetooth` and `wifi` on boot (otherwise hci0 stays soft-blocked).
# - `STOP_CHARGE_THRESH_BAT0` is deliberately unset so `battery-conserve.nix`
#   keeps owning the Lenovo 60% conservation mode without interference.
# - `nvidia` stays in `RUNTIME_PM_DRIVER_DENYLIST` so the dGPU stays under its
#   own fine-grained power management (`modules/nvidia.nix`).
{
  flake.modules.nixos.power-profile = { pkgs, ... }: {
    services.tlp = {
      enable = true;
      pd.enable = true;
      settings = {
        # Auto-switch on charger plug/unplug (AC = balanced/off, BAT = power-saver/on)
        TLP_AUTO_SWITCH = 2;
        TLP_PROFILE_AC = "BAL";
        TLP_PROFILE_BAT = "SAV";

        # Leave Lenovo's ACPI platform_profile untouched so Fn+Q stays 100% independent
        PLATFORM_PROFILE_ON_AC = "";
        PLATFORM_PROFILE_ON_BAT = "";
        PLATFORM_PROFILE_ON_SAV = "";

        # OS-level Energy Saver: CPU EPP + turbo boost
        CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
        CPU_ENERGY_PERF_POLICY_ON_BAT = "balance_performance";
        CPU_ENERGY_PERF_POLICY_ON_SAV = "power";

        CPU_BOOST_ON_AC = 1;
        CPU_BOOST_ON_BAT = 1;
        CPU_BOOST_ON_SAV = 0;

        # Extra savings on battery/power-saver
        WIFI_PWR_ON_AC = "off";
        WIFI_PWR_ON_BAT = "on";
        SOUND_POWER_SAVE_ON_AC = 0;
        SOUND_POWER_SAVE_ON_BAT = 1;

        # PCIe runtime PM: keep Nvidia on its own fine-grained PM (modules/nvidia.nix)
        RUNTIME_PM_ON_AC = "on";
        RUNTIME_PM_ON_BAT = "auto";
        RUNTIME_PM_DRIVER_DENYLIST = "amdgpu mei_me nouveau nvidia xhci_hcd";

        # Never autosuspend Bluetooth (AirPods) or USB audio
        USB_EXCLUDE_BTUSB = 1;
        USB_EXCLUDE_AUDIO = 1;

        # TLP masks systemd-rfkill; explicitly unblock Bluetooth + Wi-Fi on boot
        RESTORE_DEVICE_STATE_ON_STARTUP = 0;
        DEVICES_TO_ENABLE_ON_STARTUP = "bluetooth wifi";
      };
    };

    # Upstream nixpkgs tlp.nix omits services.dbus.packages for tlp-pd
    services.dbus.packages = [ pkgs.tlp-pd ];

    # Simple toggle to enable/disable Energy Saver without sudo
    environment.systemPackages = [
      (pkgs.writeShellScriptBin "power-save" ''
        case "''${1:-status}" in
          on)
            exec tlpctl set power-saver
            ;;
          off)
            exec tlpctl set balanced
            ;;
          toggle)
            if [ "$(tlpctl get)" = "power-saver" ]; then
              exec tlpctl set balanced
            else
              exec tlpctl set power-saver
            fi
            ;;
          status)
            if [ "$(tlpctl get)" = "power-saver" ]; then
              echo "on"
            else
              echo "off"
            fi
            ;;
          *)
            echo "Usage: power-save [on|off|toggle|status]" >&2
            exit 1
            ;;
        esac
      '')
    ];
  };
}
