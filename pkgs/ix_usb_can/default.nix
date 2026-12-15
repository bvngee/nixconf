# Kernel module containing HMS Ixxat socketCAN drivers. Downloaded from
# https://www.hms-networks.com/support/general-downloads. The tarball
# contained multiple drivers; This is only `ix_usb_can_2.0.xxx-REL.tgz`,
# for "all USB-to-CAN V2 and USB-to-CAN-FD family adapters".
{ lib, fetchurl, stdenv, kernel, kmod, kernelModuleMakeFlags, ... }:
let
  version = "2.0.520-REL";
in
stdenv.mkDerivation {
  pname = "ix_usb_can";
  version = "${version}-${kernel.version}";

  src = fetchurl {
    url = "https://hmsnetworks.blob.core.windows.net/nlw/docs/default-source/products/ixxat/monitored/pc-interface-cards/socketcan-linux.gz?sfvrsn=3eb48d7_91&download=true";
    hash = "sha256-3TTftOHJiGk8K2eZxGe6dol1jJdX+o6OSJD6dxW4GLY=";
  };

  unpackPhase = ''
    runHook preUnpack

    mkdir -p socketcan_drivers ix_usb_can_src
    tar -xzf $src -C socketcan_drivers
    cd socketcan_drivers
    tar -xzf ix_usb_can_${version}.tgz -C ../ix_usb_can_src
    cd ../ix_usb_can_src

    sourceRoot=.

    runHook postUnpack
  '';

  patches = lib.optionals (kernel.kernelAtLeast "6.17") [
    (builtins.fetchurl {
      url = "https://aur.archlinux.org/cgit/aur.git/plain/0001-ixxat_usb-Fix-for-new-can_priv-naming.patch?h=ixxat-socketcan-dkms";
      sha256 = "sha256-UmNYZ1p+2tFPhO8KeMKc82KOKDGpdf0/cJrQEH8r5Rg=";
      name = "0001-ixxat_usb-Fix-for-new-can_priv-naming.patch";
    })
  ];

  nativeBuildInputs = [ kmod ] ++ kernel.moduleBuildDependencies;

  # See the Makefile (socketcan-linux/ix_usb_can_2.0.520-REL/Makefile) for which
  # variables need to be overridden. 
  # Reference: https://wiki.nixos.org/wiki/Linux_kernel#Packaging_out-of-tree_kernel_modules
  makeFlags = kernelModuleMakeFlags ++ [
    "KERNEL_SRC=${kernel.dev}/lib/modules/${kernel.modDirVersion}/build"
    "MOD_DIR=kernel/drivers/net/can/usb/ixxat_usb"
    "INSTALL_MOD_PATH=$(out)"
    # We dont set DEST_DIR cuz we want to use `install_modules` target not `install`
  ];
  installTargets = [ "modules_install" ];

  meta = {
    description = "SocketCAN Driver for Linux";
    homepage = "https://www.hms-networks.com/support/general-downloads";
  };
}
