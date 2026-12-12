# X11 stuff is enabled mostly for testing and as a last-resort backup.
{ pkgs, ... }: {
  imports = [
    ./i3.nix
  ];

  services.xserver = {
    enable = true;
    enableCtrlAltBackspace = true;

    displayManager.startx.enable = true;

  };

  environment.systemPackages = with pkgs; [
    xclip
    xss-lock
    dex
    xdotool
    xwd
  ];

}
