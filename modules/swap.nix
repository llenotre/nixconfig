{ lib, ... }:
{
  swapDevices = lib.mkForce [
    {
      device = "/dev/disk/by-partlabel/swap";
      # Does not allow hibernation but that's alright
      randomEncryption.enable = true;
    }
  ];
}
