{ config, pkgs, pkgsUnstable, ... }: {

  environment.systemPackages = with pkgs; [
    # Image, video
    kdePackages.gwenview
    mpv
    imv
    gimp
    inkscape
    zathura

    # Office Suite
    onlyoffice-desktopeditors
    libreoffice

    # Chat/call apps
    vesktop
    element-desktop
    fractal
    zulip
    zulip-term
    slack
    zoom-us

    # Browser (firefox below)
    ungoogled-chromium

    # Utilities
    gnome-calendar
    gnome-calculator
    gnome-notes
    gnome-font-viewer
    gnome-control-center # this is NOT intended to be used outside Gnome, but still has some useful features
    gnome-disk-utility # Udisk graphical front end
    baobab # disk utilization viewer (gtk)
    gparted # partition manager
    seahorse # GUI for managing gnome-keyring entries
    #kdePackages.ark # GUI archiver for thunar-archive-plugin. Alternative is "file-roller"
    file-roller # better default over kde's ark?
    kdePackages.kcalc
    mission-center
    snapshot
    crosspipe # pipewire graph thingy
    pwvucontrol # or: pavucontrol with pipewire-pulse
    showmethekey # shows keys typed in a little gui
    qbittorrent
    pkgsUnstable.handy


    # Productivity
    freecad
    kicad
    # Davinci Resolve only lets you use your Studio key on a select of machines
    (
      if config.host.hostname == "pc"
      then davinci-resolve-studio
      else davinci-resolve
    )
    obs-studio

    # Bitwarden CLI & Desktop (note: autostart is enabled in home/programs/gui.nix)
    pkgsUnstable.bitwarden-desktop
    pkgsUnstable.bitwarden-cli
  ];


  # Thunar (further configuration is done via HM)
  programs.thunar = {
    enable = true;
    plugins = with pkgs; [
      thunar-archive-plugin
    ];
  };
  # Mount, trash, and other functionalities
  services.gvfs.enable = true;
  # Thumbnail support for images
  services.tumbler.enable = true;


  # Wireshark
  programs.wireshark = {
    package = pkgs.wireshark;
    enable = true;
    dumpcap.enable = true;
    usbmon.enable = true;
  };
  users.users.${config.host.mainUser}.extraGroups = [ "wireshark" ];


  # KDEConnect (note this also opens TCP/UDP ports for kdeconnect)
  programs.kdeconnect.enable = true;


  # Firefox
  programs.firefox.enable = true;
  # Bitwarden in nixpkgs still dont expose this, so we'll let bitwarden-desktop
  # set it up manually in ~/.mozilla
  # https://github.com/NixOS/nixpkgs/issues/347350#issuecomment-4313149990
  # programs.firefox.nativeMessagingHosts.packages = [
  #   # Note: ~/.mozilla must be created for bitwarden-desktop to be able to
  #   # install it's native-messaging-hosts file!
  #   pkgsUnstable.bitwarden-desktop
  # ];


  # A system profiler app (not even sure if I'll use this but it looks neat)
  services.sysprof.enable = true;
}
