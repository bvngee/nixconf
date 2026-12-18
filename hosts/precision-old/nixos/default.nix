# Custom configuration for old beafy Dell Precision laptop
{ lib, config, pkgs, pkgsUnstable, ... }: {
  imports = [
    ./hardware-configuration.nix
    ./nvidia.nix
  ];

  # Stolen from nixos-hardware
  boot.kernelParams = [ "i915.enable_fbc=1" "i915.enable_psr=2" ]; # "i915.modeset=1" is apparently deprecated

  # Force i915 driver to load BEFORE anything nvidia-related. Fixes a race
  # condition that causes anything chromium-based to take multiple minutes
  # to start and to spam literal gigabytes of journal logs. See:
  # https://forums.developer.nvidia.com/t/550-54-14-cannot-create-sg-table-for-nvkmskapimemory-spammed-when-launching-chrome-on-wayland/284775/37
  # https://www.reddit.com/r/archlinux/comments/1cn10w4/nvidia_drm_cannot_create_sg_table_message_spam_in/
  # https://issues.chromium.org/issues/351095641
  boot.kernelModules = lib.mkOrder 100 [ "i915" ];

  hardware.graphics.extraPackages = [ pkgs.intel-media-driver ];
  hardware.graphics.extraPackages32 = [ pkgs.pkgsi686Linux.intel-media-driver ];

  system.stateVersion = "24.05";

  # So we can consistently port-forward using ipv4 with xfinity app
  networking.enableIPv6 = false;

  # services.caddy = {
  #   enable = true;
  #   email = config.host.mainUserEmail;
  #   openFirewall = true;
  #
  #   virtualHosts."media.formulaslug.com" = {
  #     extraConfig = ''
  #       reverse_proxy localhost:2283
  #     '';
  #   };
  #   virtualHosts."cameron.media" = {
  #     extraConfig = ''
  #       reverse_proxy pint.local:2083
  #     '';
  #   };
  # };

  # https://wiki.nixos.org/wiki/Immich
  # Notes:
  # - how I upload from zip folder:             immich-go upload from-folder --server=http://precision-old.local:2283 --api-key=P7NOwDnTRdEBYsqWJMuftahXimXLsy7ZAgQg7I9Xx6E --pause-immich-jobs=true --concurrent-tasks=12 --manage-raw-jpeg=StackCoverRaw --manage-burst=Stack --manage-heic-jpeg=StackCoverJPG --into-album="FS Comp 2026" --tag="import/2026-12-14" ./folder.zip
  # - how I upload from google photos takeout:  immich-go upload from-google-photos --server=http://precision-old.local:2283 --api-key=P7NOwDnTRdEBYsqWJMuftahXimXLsy7ZAgQg7I9Xx6E --concurrent-tasks=12 --sync-albums --manage-raw-jpeg=StackCoverRaw --manage-burst=Stack --manage-heic-jpeg=StackCoverJPG ./takeout-xxx-1.zip
  services.immich = {
    enable = true;
    package = pkgsUnstable.immich;

    database.enable = true;
    machine-learning.enable = true;

    # Bind http server to all interfaces
    host = "";
    # # Open http server port. This is fine because we won't port-forward anything and
    # # will only use the tailscale interface behind nginx on my oci server
    # openFirewall = true;
    # Use Caddy reverse proxy to serve this.
    openFirewall = true;

    # Path to Samba mount
    mediaLocation = "/mnt/formula_slug_media";

    # null gives access to all hardware aacceleration devices
    accelerationDevices = null;
  };
  users.users.immich.extraGroups = [ "video" "render" ];

  # I don't really think immich-public-proxy's interface will work for us at scale
  # services.immich-public-proxy = {
  #   enable = false;
  #   immichUrl = "http://localhost:2283";
  #   publicBaseUrl = "https://media.formulaslug.com";
  #   upload.enable = true;
  # };

  # Give myself equal perms as immich to access the share
  users.users.${config.host.mainUser}.extraGroups = [ "immich" ];

  # services.nginx = {
  #   enable = true;
  #   ena
  # };
}
