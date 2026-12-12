{ self, nixpkgs, inputs }:
let
  # Make a NixOS system.
  # Note: the `system` for each host comes from `nixpkgs.hostPlatform`
  # as set in hosts/<host>/nixos/hardware-configuration.nix.
  mkNixosSystem = { imports }: nixpkgs.lib.nixosSystem {
    modules = [ ../modules ] ++ imports;
    specialArgs = { inherit self inputs; };
  };

  commonNixosModules = [
    ../nixos/common.nix

    ../nixos/nix.nix
    ../nixos/nix-ld.nix
    ../nixos/envfs.nix
    ../nixos/users.nix

    ../nixos/hardware/firmware.nix
    ../nixos/hardware/power.nix
    ../nixos/hardware/network.nix
    ../nixos/hardware/filesystems.nix
    ../nixos/hardware/containerization.nix

    ../nixos/boot/systemd-boot.nix
    ../nixos/boot/kernel.nix
    ../nixos/boot/binfmt.nix

    ../nixos/programs/xremap.nix
    ../nixos/programs/ssh.nix
    ../nixos/programs/tailscale.nix
    ../nixos/programs/zsh.nix
  ];
  graphicalNixosModules = [
    ../nixos/graphical.nix

    ../nixos/greetd.nix
    ../nixos/wayland
    ../nixos/x11

    ../nixos/programs/gui.nix

    ../nixos/hardware/printing.nix
    ../nixos/hardware/backlight.nix
    ../nixos/hardware/graphics.nix
    ../nixos/hardware/nvidia-common.nix
    ../nixos/hardware/usb.nix
    ../nixos/hardware/audio.nix
    ../nixos/hardware/aic8800.nix
    ../nixos/hardware/bluetooth.nix
    ../nixos/hardware/libinput.nix
    ../nixos/hardware/qmk.nix
    ../nixos/hardware/zmk.nix
    ../nixos/hardware/can.nix
  ];
in
{
  "pc" = mkNixosSystem {
    imports = [
      ../hosts/pc/profile.nix
      ../hosts/pc/nixos

      ../nixos/programs/gaming.nix

      ../nixos/kde.nix
      ../nixos/hardware/openrgb.nix
      ../nixos/hardware/ssd.nix
      ../nixos/hardware/vms.nix
    ] ++ commonNixosModules ++ graphicalNixosModules;
  };
  "latitude" = mkNixosSystem {
    imports = [
      ../hosts/latitude/profile.nix
      ../hosts/latitude/nixos

      ../nixos/kde.nix
      ../nixos/hardware/ssd.nix
    ] ++ commonNixosModules ++ graphicalNixosModules;
  };
  "precision" = mkNixosSystem {
    imports = [
      ../hosts/precision/profile.nix
      ../hosts/precision/nixos

      ../nixos/programs/gaming.nix

      ../nixos/kde.nix
      ../nixos/hardware/vms.nix
      ../nixos/hardware/ssd.nix
    ] ++ commonNixosModules ++ graphicalNixosModules;
  };
  "precision-old" = mkNixosSystem {
    imports = [
      ../hosts/precision-old/profile.nix
      ../hosts/precision-old/nixos

      ../nixos/programs/gaming.nix

      ../nixos/kde.nix
      ../nixos/hardware/vms.nix
      ../nixos/hardware/ssd.nix
    ] ++ commonNixosModules;
  };
  "zerothink" = mkNixosSystem {
    imports = [
      ../hosts/zerothink/profile.nix
      ../hosts/zerothink/nixos

      ../nixos/kde.nix
      ../nixos/hardware/vms.nix
      ../nixos/hardware/ssd.nix
    ] ++ commonNixosModules ++ graphicalNixosModules;
  };
}
