{ config, pkgs, ... }: {
  imports = [
    # Hyprland's HM config is a bit beafy (ugh) so it's separate
    ./hyprland.nix
  ];

  # Sway
  # With a litle manual effort in the config, there's no need for HM module management!
  # wayland.windowManager.sway = {
  #   enable = true;
  #   # Only use the NixOS module's sway package to avoid duplication.
  #   # Note: this breaks config auto-reloading
  #   package = null;
  #
  #   systemd.enable = true;
  #   systemd.xdgAutostart = true;
  #   systemd.variables = [ "--all" ];
  #   systemd.dbusImplementation = "broker";
  # };

  # Niri
  # No need for HM module management at all! (option doesn't exist yet)
  # wayland.windowManager.niri = {
  #   enable = false;
  # };

  # screen idle
  services.swayidle =
    let
      swaylockCommand = "${pkgs.swaylock}/bin/swaylock -f -i ${config.host.wallpaper}";
    in
    {
      enable = true;
      extraArgs = [ "-d" ];
      events = {
        # triggered by systemctl suspend:
        "before-sleep" = "${pkgs.systemd}/bin/loginctl lock-session";
        # triggered by loginctl lock-session:
        "lock" = swaylockCommand;
      };
      timeouts = [
        { timeout = 297; command = ''${pkgs.libnotify}/bin/notify-send "Sleeping system in 3 seconds..."''; }
        { timeout = 298; command = ''${pkgs.libnotify}/bin/notify-send "Sleeping system in 2 seconds..."''; } # shits not working bruh
        { timeout = 299; command = ''${pkgs.libnotify}/bin/notify-send "Sleeping system in 1 second... "''; }
        { timeout = 300; command = ''${pkgs.playerctl}/bin/playerctl pause & ${swaylockCommand}''; }

        { timeout = 600; command = "${pkgs.systemd}/bin/systemctl suspend"; } # triggers before-sleep event
      ];
    };

  xdg.configFile."swaylock/config".text = ''
    ignore-empty-password
    show-failed-attempts
    indicator-idle-visible
    indicator-caps-lock
    font="Inter"
    font-size=16
  '';

}
