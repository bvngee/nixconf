{ pkgsUnstable, ... }: {
  services = {
    kdeconnect = {
      enable = true; # kdeconnectd systemd service
      indicator = true; # Tray component
    };
  };

  xdg.autostart.entries = [
    # Note: Installed in nixos/programs/bitwarden.nix due to
    # https://github.com/nix-community/home-manager/issues/5559
    "${pkgsUnstable.bitwarden-desktop}/share/applications/bitwarden.desktop"
  ];
}
