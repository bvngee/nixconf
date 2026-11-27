{ lib, config, pkgs, pkgsUnstable, inputs, ... }: {
  imports = [
    ./environment.nix
  ];

  # Hyprland. Plugins are added via the home manager module.
  programs.hyprland = {
    enable = true;
    # I prefer not having a python wrapper around my compositors. I use the
    # basic sytemd target from the Hyprland HM module instead
    withUWSM = false;

    # TODO(hyprland 0.56.1). I refuse to update at this point
    package = inputs.nixpkgs-hyprland.legacyPackages.${pkgs.stdenv.hostPlatform.system}.hyprland;
  };

  # Sway
  programs.sway = {
    enable = true;
    xwayland.enable = true;
    package = pkgsUnstable.swayfx;

    extraOptions = lib.mkIf (config.host.isNvidia) [
      "--unsupported-gpu"
    ];
    extraPackages = [ ]; # Everything needed installed in wayland
  };
  systemd.user.targets.sway-session.wants = [ "xdg-desktop-autostart.target" ];
  systemd.user.targets.sway-session.before = [ "xdg-desktop-autostart.target" ];

  # Niri
  programs.niri = {
    enable = true;
    useNautilus = false;
  };

  # X11 on Wayland. This just sets up /share/X11 outputs to be linked, it's up
  # to the compositor to actually setup XWayland
  programs.xwayland.enable = true;

  # XDG Desktop Portals
  xdg.portal = {
    enable = true;
    xdgOpenUsePortal = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-gtk # For all wayland compositors
      pkgs.xdg-desktop-portal-gnome # For Niri screencast
    ];

    config.common = {
      default = [ "gtk" ];
      # Preffered secret-service provider. Installed in desktop.nix
      "org.freedesktop.impl.portal.Secret" = [ "gnome-keyring" ];
    };

    # Note: hyprland.enable does this already. Kept for explicitness sake
    config.hyprland = {
      default = [ "hyprland" "gtk" ];
    };

    # Note: niri.enable does this already. Kept for explicitness sake
    config.niri = {
      default = [ "gnome" "gtk" ];
    };

    # Note: sway.enable does this already. Kept for explicitness sake
    wlr.enable = true;
    wlr.settings = {
      screencast = {
        # output_name = "HDMI-A-1";
        # max_fps = 30;
        # exec_before = "disable_notifications.sh";
        # exec_after = "enable_notifications.sh";
        chooser_type = "simple";
        chooser_cmd = "${pkgs.slurp}/bin/slurp -f 'Monitor: %o' -or";
      };
    };
    config.sway = {
      default = [ "gtk" ];
      "org.freedesktop.impl.portal.ScreenCast" = "wlr";
      "org.freedesktop.impl.portal.Screenshot" = "wlr";
      # ignore inhibit bc gtk portal always returns as success,
      # despite sway/the wlr portal not having an implementation,
      # stopping firefox from using wayland idle-inhibit
      "org.freedesktop.impl.portal.Inhibit" = "none";

      # Hyprland ships a deprecated UseIn thing that makes it spawn if nobody
      # else claims to implement this.
      "org.freedesktop.impl.portal.GlobalShortcuts" = "none";
    };
  };


  environment.systemPackages = with pkgs; [
    xwayland-satellite # for non-wlroots compositors that don't impl xwayland natively
    grim
    slurp
    wl-clipboard
    wlr-randr
    wf-recorder
    wev
    libnotify
    playerctl
    satty
    hyprpicker
    wlsunset
    woomer
    app2unit # standalone compositors should try to always use this to launch apps
    fuzzel
    swaybg # can go back to awww if I want animated wp switching
    awww
    wayland-pipewire-idle-inhibit
    swaysome # better Sway workspace management

    # Preferred PolKit agent
    # (note that since these binaries are in /libexec we 
    # have to move them to /bin so they get added to PATH)
    (pkgs.runCommand "mate-polkit-bin" { } ''
      mkdir -p $out/bin
      for bin in ${mate-polkit}/libexec/*; do 
        ln -s "$bin" $out/bin/$(basename "$bin")
      done
    '')
    # pantheon.pantheon-agent-polkit
    # kdePackages.polkit-kde-agent
  ];


  # NOTE: The below is not needed for Hyprland anymore, as it is solved by UWSM
  # or the HM module's `systemd.enable`. Kept here anyways for archival purposes
  # -------------------------------------------------------------------------------------------
  # Replicates `systemctl --user import-environment PATH && systemctl --user restart xdg-desktop-portal.service`
  # which is a temporary fix for the "No Apps available" error when apps try to use the OpenURI portal. Refs:
  # https://github.com/flatpak/xdg-desktop-portal-gtk/issues/440
  # https://github.com/NixOS/nixpkgs/issues/189851
  # https://discourse.nixos.org/t/clicked-links-in-desktop-apps-not-opening-browers/29114/27
  # https://github.com/NixOS/nixpkgs/issues/279434
  #
  # systemd.user.extraConfig = ''
  #   DefaultEnvironment="PATH=/run/wrappers/bin:/etc/profiles/per-user/%u/bin:/nix/var/nix/profiles/default/bin:/nix/var/nix/profiles/per-user/%u/profile/bin:/run/current-system/sw/bin"
  # '';
}
