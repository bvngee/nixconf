# Custom configuration for Dell Precision laptop
# See: www.delltechnologies.com/asset/en-ie/products/workstations/technical-support/precision-5490-spec-sheet.pdf
{ config, lib, pkgs, ... }: {
  imports = [
    ./hardware-configuration.nix
    ./nvidia.nix
  ];

  boot.kernelParams = [
    # Experiment: try new intel igpu driver. TODO: when update to newer kernel, try this again!!
    # "i915.force_probe=!7d55"
    # "xe.force_probe=7d55"
  ];
  boot.kernelModules = [
    # For ipu6 camera loopback device
    "v4l2loopback"
  ];

  hardware.graphics.extraPackages = [ pkgs.intel-media-driver ];
  hardware.graphics.extraPackages32 = [ pkgs.pkgsi686Linux.intel-media-driver ];

  # Hack: Vulkan apps (Gtk3's OpenGL components, and all Gtk4 apps) love to
  # choose the discrete GPU thanks to Nvidia drivers. On PRIME systems, it takes
  # literally 2+ seconds for every app startup because it has to wake the GPU
  # (possibly nvidia driver bug also), and we don't want that anyway because 
  # it's bad for performance. I could not for the life of me figure out
  # another environment variable that Gtk respects to change the GPU priority,
  # so we must resort to globally disabling vulkan for GTK (other vulkan apps
  # will still use the dGPU).
  # https://gitlab.gnome.org/GNOME/gtk/-/work_items/6689
  # https://forums.developer.nvidia.com/t/550-67-nvidia-vulkan-icd-wakes-up-dgpu-on-initialization-and-exit/288095/12
  # environment.sessionVariables.GSK_RENDERER = "gl";
  # Alternatively, we could forcefully limit the Vulkan driver selection for all
  # apps:
  environment.sessionVariables.VK_LOADER_DRIVERS_DISABLE = "*nvidia*";

  # To enroll: `fprintd-enroll`
  services.fprintd.enable = true;

  # For the laptop camera
  hardware.ipu6 = {
    enable = true;
    platform = "ipu6ep";
  };
  # TODO(26.11 I think): https://github.com/NixOS/nixpkgs/commit/14c9cb7e4f1010c85e909ed7014811d27c99b363
  systemd.services.v4l2-relayd-ipu6.preStart = lib.mkOverride 0 ''
    mkdir -p "$(dirname "$V4L2_DEVICE_FILE")"
    ${config.boot.kernelPackages.v4l2loopback.bin}/bin/v4l2loopback-ctl \
      add --name "Intel MIPI Camera" --exclusive-caps=1 --buffers 8 \
      ${toString config.hardware.ipu6.videoDeviceNumber} || [ $? -eq 17 ]
    echo /dev/video${toString config.hardware.ipu6.videoDeviceNumber} > "$V4L2_DEVICE_FILE"
  '';
  # Manual testing of the v4l2-relayd service shows that the default YUV output
  # format makes the service crash in a loop. Just setting it to output the same
  # as the input (NV12) lets it work just fine. Reference:
  # https://gitlab.com/vicamo/v4l2-relayd/-/blob/main/data/systemd/v4l2-relayd%40.service?ref_type=heads#L16
  # (looks like the NixOS module defaults are different from upstream)
  services.v4l2-relayd.instances.ipu6.output.format = config.services.v4l2-relayd.instances.ipu6.input.format;


  system.stateVersion = "25.11";
}
