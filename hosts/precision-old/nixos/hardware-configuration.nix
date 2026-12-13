{ pkgs, config, lib, modulesPath, ... }:

{
  imports =
    [ (modulesPath + "/installer/scan/not-detected.nix")
    ];

  boot.initrd.availableKernelModules = [ "xhci_pci" "ahci" "nvme" "usb_storage" "sd_mod" "rtsx_pci_sdmmc" ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ "kvm-intel" ];
  boot.extraModulePackages = [ ];

  fileSystems."/" =
    { device = "/dev/disk/by-uuid/8cd3d4d8-f6df-4a54-909e-fab018c1c223";
      fsType = "ext4";
    };

  fileSystems."/boot" =
    { device = "/dev/disk/by-uuid/6C16-CAA2";
      fsType = "vfat";
      # added by "mount -o umask=077" which I think is new in the install manual?
      options = [ "fmask=0077" "dmask=0077" ];
    };

  # https://wiki.nixos.org/wiki/Samba#Samba_Client
  environment.systemPackages = [ pkgs.cifs-utils ];
  fileSystems."/mnt/formula_slug_media" = {
    device = "//nasstation.local/formula_slug_media";
    fsType = "cifs";
    options =
      let
        automount_opts = "x-systemd.automount,x-systemd.idle-timeout=60,x-systemd.device-timeout=5s,x-systemd.mount-timeout=5s";
        creds_file = "/etc/nasstation_creds_fs";
      in
      # We'll add ourselves to immich group so we can access too
      [ "${automount_opts},credentials=${creds_file},gid=immich,uid=immich,file_mode=0660,dir_mode=0770" ];
  };

  swapDevices = [ ];

  # Enables DHCP on each ethernet and wireless interface. In case of scripted networking
  # (the default) this is the recommended approach. When using systemd-networkd it's
  # still possible to use this option, but it's recommended to use it in conjunction
  # with explicit per-interface declarations with `networking.interfaces.<interface>.useDHCP`.
  networking.useDHCP = lib.mkDefault true;
  # networking.interfaces.enp0s31f6.useDHCP = lib.mkDefault true;
  # networking.interfaces.wlp2s0.useDHCP = lib.mkDefault true;

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
