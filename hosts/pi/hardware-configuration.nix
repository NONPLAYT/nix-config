{ lib, ... }:

{
  boot.initrd.availableKernelModules = [
    "xhci_pci"
    "pcie_brcmstb"
    "reset_raspberrypi"
    "usbhid"
    "usb_storage"
    "uas"
    "sd_mod"
    "vc4"
  ];

  fileSystems."/" = {
    device = "/dev/disk/by-label/NIXOS_SD";
    fsType = "ext4";
    options = [ "noatime" ];
  };

  nixpkgs.hostPlatform = lib.mkDefault "aarch64-linux";
  hardware.enableRedistributableFirmware = true;
}
