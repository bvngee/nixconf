{ config, pkgs, ... }: {
  environment.systemPackages = with pkgs; [
    virt-manager
    virt-viewer
    virtiofsd
    # requires compiling from source (it's just an alias for an override on libguestfs)
    libguestfs-with-appliance
  ];

  programs.virt-manager.enable = true;

  virtualisation = {
    libvirtd.enable = true;
    libvirtd.onBoot = "ignore";
  };

  users.users.${config.host.mainUser}.extraGroups = [ "libvirtd" ];
}
