{ config, lib, pkgs, ... }: {
  # Miscellanous configurations shared between ALL nixos variations: graphical, server, etc.

  # We use the tzupdate service for automatic imperative timezone setting based
  # on geolocation. Sets `time.timeZone to null`
  services.tzupdate.enable = true;
  services.tzupdate.timer.enable = true;
  services.tzupdate.timer.interval = "hourly";

  i18n.defaultLocale = "en_US.UTF-8";

  console = {
    packages = with pkgs; [ terminus_font ];
    earlySetup = true;
    #font = "Lat2-Terminus16";
    font = "${pkgs.terminus_font}/share/consolefonts/ter-v24n.psf.gz";
    keyMap = "us";
  };

  # Enable all documentation (incl. developer-specific stuff)
  documentation = {
    enable = true;
    man.enable = true;
    man.cache.enable = false;
    info.enable = true;
    doc.enable = true;
    dev.enable = true;
  };

  environment.systemPackages = with pkgs; [
    man-pages # Linux development man pages
    git # Useful when debugging/installing
  ];

  # Dbus implementation that's supposed to bring higher perf and compatibility
  services.dbus.implementation = "broker";

  # Service to manage unpriviledged processes' access to priviledged processes
  security.polkit.enable = true;

  # Hands out realtime scheduling priority to user processes on demand
  security.rtkit.enable = true;

  # Modify how laptop lidSwitch/powerKey is handled
  services.logind.settings.Login = lib.mkIf (config.host.isMobile) {
    HandleLidSwitch = "suspend";
    HandleLidSwitchDocked = "ignore";
    HandleLidSwitchExternalPower = "suspend";
    HandlePowerKey = "suspend";
    HandlePowerKeyLongPress = "poweroff";
  };

}
