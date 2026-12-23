{ ... }:
{
  imports = [
    ./hardware-configuration.nix
  ];

  # Monitor layout: U32R59x on the left, U32J59x on the right
  environment.etc."sway/config.d/60-outputs.conf".text = ''
    output "Samsung Electric Company U32R59x H4ZMC01497" pos 0 0
    output "Samsung Electric Company U32J59x H4LR200473" pos 3840 0
  '';

  # RTX 4060 with the proprietary driver
  services.xserver.videoDrivers = [ "nvidia" ];
  # Open kernel modules are the recommended ones on Turing and newer
  hardware.nvidia.open = true;

  # The firmware still flags the iGPU as the boot GPU, so wlroots would render
  # on it and copy every frame to the NVIDIA card.
  # Give the NVIDIA card a stable name and pin sway to it.
  services.udev.extraRules = ''
    SUBSYSTEM=="drm", KERNEL=="card[0-9]*", KERNELS=="0000:01:00.0", SYMLINK+="dri/nvidia-card"
  '';
  programs.sway = {
    # Sway refuses to start when the proprietary driver is loaded
    extraOptions = [ "--unsupported-gpu" ];
    extraSessionCommands = ''
      export WLR_DRM_DEVICES=/dev/dri/nvidia-card
    '';
  };

  # Disable Turbo Boost: works around crashes caused by the i9-13900K's
  # Vmin Shift Instability by keeping the CPU at base clocks/voltages
  # https://www.intel.com/content/www/us/en/support/articles/000102331/processors.html
  systemd.tmpfiles.rules = [
    "w /sys/devices/system/cpu/intel_pstate/no_turbo - - - - 1"
  ];

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.05"; # Did you read the comment?
}
