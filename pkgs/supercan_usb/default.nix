{ fetchFromGitHub, stdenv, kernel, kmod, kernelModuleMakeFlags, ... }:
let
  version = "0.2.11";
in
stdenv.mkDerivation {
  pname = "supercan_usb";
  version = "${version}-${kernel.modDirVersion}";

  src = fetchFromGitHub {
    owner = "jgressmann"; # Rombutan
    repo = "supercan-linux";
    # rev = "2be5a6593b27ab3a17f2f5438663814605dc5346"; # old
    rev = "c400c25829842c4ab981aab8a91bcbc76295a7ab";
    hash = "sha256-BqWK0jfrqgEibzvEkm4hLbM42XdHHv7ZJjwpBN3VNT0=";
  };

  postUnpack = let
    supercan = fetchFromGitHub {
      owner = "jgressmann";
      repo = "supercan";
      # rev = "d97ae7d9d3e39891f6330ed87aece40ce7668fe3"; # old
      rev = "3ae3658a1051c158cb722738d8c7011e4a77f21d";
      hash = "sha256-3BJ95MaQwJ9IaCJyX0J+3hzkndhGeS5Vqo9AQxPm95s=";
    };
  in ''
    cd $sourceRoot/supercan_usb-0.2.11
    cp -r ${supercan}/src/supercan.h .

    sourceRoot=.
    echo $sourceRoot
  '';

  # dontConfigure = true;
  # kernel = kernel.dev;
  # kernelVersion = kernel.modDirVersion;

  nativeBuildInputs = [ kmod ] ++ kernel.moduleBuildDependencies;

  # Reference: https://wiki.nixos.org/wiki/Linux_kernel#Packaging_out-of-tree_kernel_modules
  makeFlags = kernelModuleMakeFlags ++ [
    "KERNELRELEASE=${kernel.modDirVersion}"
    "INSTALL_MOD_PATH=$(out)"
  ];

  # This kernel module doesn't provide a real Makefile, so we have to fake it
  # here almost completely :skull:

  buildTargets = [ "modules" ];
  buildFlags = [
    "-C"
    "${kernel.dev}/lib/modules/${kernel.modDirVersion}/build"
    "M=$(PWD)"
  ];

  installTargets = [ "modules_install" ];
  installFlags = [
    "-C"
    "${kernel.dev}/lib/modules/${kernel.modDirVersion}/build"
    "M=$(PWD)"
  ];

  meta = {
    description = "SuperCAN Linux Driver";
    homepage = "https://github.com/jgressmann/supercan-linux";
  };
}
