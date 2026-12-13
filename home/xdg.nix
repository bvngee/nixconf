{ config, lib, ... }: {
  xdg.enable = true;

  xdg.mimeApps = rec {
    enable = config.host.isGraphical;

    associations.added = defaultApplications;
    defaultApplications =
      let
        browser = [ "firefox.desktop" ];
      in
      {
        "text/html" = browser;
        "x-scheme-handler/http" = browser;
        "x-scheme-handler/https" = browser;
        "x-scheme-handler/ftp" = browser;
        "x-scheme-handler/about" = browser;
        "x-scheme-handler/unknown" = browser;
        "x-scheme-handler/element" = [ "element-desktop.desktop" ];
        "x-scheme-handler/terminal" = "com.mitchellh.ghostty.desktop";
        "application/x-extension-htm" = browser;
        "application/x-extension-html" = browser;
        "application/x-extension-shtml" = browser;
        "application/xhtml+xml" = browser;
        "application/x-extension-xhtml" = browser;
        "application/x-extension-xht" = browser;
        "application/json" = browser;

        #"application/x-xz-compressed-tar" = ["org.kde.ark.desktop"];
        "application/x-xz-compressed-tar" = [ "org.gnome.FileRoller" ];

        "audio/*" = [ "mpv.desktop" ];
        "video/*" = [ "mpv.desktop" ];
        "image/*" = [ "gwenview.desktop" ]; # imv.desktop?

        "inode/directory" = [ "thunar.desktop" ];
      };
  };

  # This fixes the constant override warnings when apps write to mimeapps.list
  xdg.configFile."mimeapps.list" = lib.mkIf (config.host.isGraphical) {
    force = true;
  };

  xdg.userDirs = {
    enable = true;
    createDirectories = true;
    setSessionVariables = true;
    extraConfig = lib.mkIf (config.host.isGraphical) {
      SCREENSHOTS = "${config.xdg.userDirs.pictures}/Screenshots";
    };
  };

  xdg.autostart = {
    enable = config.host.isGraphical;
    # Prevent random apps from writing xdg autostart files. This way only HM
    # modules can add autostart entries
    readOnly = true;
  };

  xdg.terminal-exec = {
    enable = config.host.isGraphical;

    settings = {
      default = [ "com.mitchellh.ghostty.desktop" ];
    };
  };
}
