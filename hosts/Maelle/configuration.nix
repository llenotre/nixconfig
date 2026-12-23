{ ... }:
{
  imports = [
    ./hardware-configuration.nix
  ];

  # Monitor layout: U32R59x (DP-1) on the left, U32J59x (DP-2) on the right
  environment.etc."sway/config.d/60-outputs.conf".text = ''
    output DP-1 pos 0 0
    output DP-2 pos 3840 0
  '';

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.05"; # Did you read the comment?
}
