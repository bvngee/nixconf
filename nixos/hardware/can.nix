# To get the socketCAN interface up and running with a CAN-to-USB adapter, run
# this command (assuming a 500kbaud CAN bus):
#
# $ sudo ip link set up can0 type can bitrate 500000

{ pkgs, config, ... }: {

  boot.extraModulePackages = [
    (config.boot.kernelPackages.callPackage ../../pkgs/ix_usb_can {})

    (config.boot.kernelPackages.callPackage ../../pkgs/supercan_usb {})
  ];

  boot.kernelModules = [ "ix_usb_can" "supercan_usb" ];

  environment.systemPackages = with pkgs; [
    # CLI tools for interfacing with socketCAN interfaces
    can-utils

    # GUI tool for interfacing with socketCAN interfaces
    savvycan
  ];
}
