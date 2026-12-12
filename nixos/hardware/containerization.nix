{ config, pkgs, ... }: {
  environment.systemPackages = with pkgs; [
    # not sure if I really need these?
    podman-compose

    # lets you explore docker container layers
    dive

    # useful for things like moving images between registries and other locations or 
    # inspecting images without downloading
    skopeo # note: nix2container contains a patched version with support for a "nix:" source type
  ]
  ++ lib.optionals (config.host.isGraphical) [
    # nice wine/proton wrapper using gtk4
    bottles

    # basically a docker/podman wrapper that simplifies making tightly-integrated linux containers
    # NOTE(https://github.com/89luca89/distrobox/issues/1229):
    # put "skip_workdir=1" in ~/.config/distrobox/distrobox.conf
    distrobox
  ];

  virtualisation = {
    docker = {
      # Sticking with Podman and its docker compatibility
      enable = false;
      # # Enable, but only via socket activation. If false, then --restart=always
      # # containers won't restart on boot. False is better for graphical systems
      # # to save boot time / memory
      # enableOnBoot = !config.host.isGraphical;
      #
      # # NOTE: To reclaim a ton of disk space from unused build/image cache that
      # # `docker rmi` doesn't get (for me it was in `/var/lib/docker/containerd/daemon`),
      # # use `docker system prune`!! 
      # daemon.settings = {
      #   features = {
      #     # This makes docker use containerd's image store instead of it's own,
      #     # which supports multiarch images (among other things).
      #     # https://docs.docker.com/build/building/multi-platform/#enable-the-containerd-image-store
      #     # https://github.com/docker/roadmap/issues/371
      #     "containerd-snapshotter" = true;
      #   };
      # };
    };
    podman = {
      enable = true;
      dockerCompat = true;
      dockerSocket.enable = true;

      defaultNetwork.settings.dns_enabled = true;
    };
  };

  # replaces [docker/podman].enableNvidia
  hardware.nvidia-container-toolkit.enable = config.host.isNvidia;

  # This is a security risk, just use `sudo docker` instead
  # users.users.${config.host.mainUser}.extraGroups = [ "docker" ];
}
