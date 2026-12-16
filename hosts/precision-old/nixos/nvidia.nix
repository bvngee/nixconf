{ config, ... }: {
  # For a more thorough nvidia config, see my pc's nvidia settings.
  # Partially stolen from nixos-hardware
  hardware.nvidia = {
    nvidiaSettings = true;
    nvidiaPersistenced = true; # keep gpu awake for headless operation. Also allows boost clock from 696Mhz to 1038Mhz!
    modesetting.enable = true;
    powerManagement.enable = false; # not new enough to support this
    open = false;
    prime = {
      intelBusId = "PCI:0:2:0";
      nvidiaBusId = "PCI:1:0:0";
      offload.enable = true;
      offload.enableOffloadCmd = true;
    };
    # This GPU was dropped from >580
    package = config.boot.kernelPackages.nvidiaPackages.legacy_580;
  };
  boot.blacklistedKernelModules = [ "nouveau" ];
  #environment.variables.VDPAU_DRIVER = "nvidia";

  services.xserver.videoDrivers = [ "nvidia" ];
}
