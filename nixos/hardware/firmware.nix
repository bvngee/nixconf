{ lib, pkgs, config, ... }: {
  # Installs linux-firmware and a bunc of other things, but not the proprietary
  # ones like XBox One or various Broadcom devices.
  # Alternatively, we could enable:
  # # hardware.enableAllFirmware = true;
  hardware.enableRedistributableFirmware = true;

  # https://fwupd.org/
  services.fwupd.enable = config.host.isGraphical;
  # GUI for managing fwupd (checking and installing firmware)
  environment.systemPackages = lib.optionals (config.host.isGraphical) [
    pkgs.gnome-firmware
  ];

  hardware.wirelessRegulatoryDatabase = true;
}
