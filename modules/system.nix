{ config, pkgs, username, hostname, ... }:
let
  noctalia = "${config.programs.noctalia.package}/bin/noctalia";
  zen = "${config.home-manager.users.${username}.programs.zen-browser.finalPackage}/bin/zen-beta";
  # `x86_64-elf-ld` and `i686-elf-ld` for Maestro
  elfBinutils =
    config:
    (import pkgs.path {
      localSystem = pkgs.stdenv.hostPlatform.system;
      crossSystem = { inherit config; };
    }).buildPackages.binutils-unwrapped;
in
{
  boot = {
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };
    kernelPackages = pkgs.linuxPackages_latest;
  };

  time.timeZone = "Europe/Paris";
  i18n = {
    defaultLocale = "en_GB.UTF-8";
    extraLocaleSettings = {
      LC_ADDRESS = "fr_FR.UTF-8";
      LC_IDENTIFICATION = "fr_FR.UTF-8";
      LC_MEASUREMENT = "fr_FR.UTF-8";
      LC_MONETARY = "fr_FR.UTF-8";
      LC_NAME = "fr_FR.UTF-8";
      LC_NUMERIC = "fr_FR.UTF-8";
      LC_PAPER = "fr_FR.UTF-8";
      LC_TELEPHONE = "fr_FR.UTF-8";
      LC_TIME = "fr_FR.UTF-8";
    };
  };

  users.users.${username} = {
    isNormalUser = true;
    description = "Luc Lenôtre";
    extraGroups = [ "i2c" "networkmanager" "wheel" ];
    packages = with pkgs; [
      # General apps
      alacritty
      btop
      curl
      discord
      gnome-calculator
      signal-desktop
      xxd

      # Development tools
      clang
      claude-code
      direnv
      (elfBinutils "i686-elf")
      (elfBinutils "x86_64-elf")
      elfutils
      gcc
      git
      gnumake
      grub2
      lld
      mtools
      qemu
      rustup
      xorriso
    ];
  };

  # External monitors expose no sysfs backlight, so their brightness is only
  # reachable over DDC/CI
  hardware.i2c.enable = true;

  environment.systemPackages = with pkgs; [
    ddcutil
    loupe
    wl-clipboard
    # Backend of noctalia's `jonilchan/display-manager` plugin
    (python3.withPackages (ps: [ ps.pillow ]))
  ];

  fonts = {
    packages = with pkgs; [ maple-mono.NF ];
    fontconfig.defaultFonts.monospace = [ "Maple Mono NF" ];
  };

  # Installs vim system-wide and sets EDITOR=vim
  programs.vim = {
    enable = true;
    defaultEditor = true;
  };

  # Sway config
  environment.etc."sway/config.d/50-local.conf".text = ''
    font pango:Maple Mono NF 10

    # Disable swaybar to replace it with noctalia's bar
    bar bar-0 {
      mode invisible
      status_command true
    }

    # Sway auto-picks scale 2 on HiDPI panels; force 100%
    output * scale 1

    # Avoid double types due to the same keyboard being exposed as several types of keyboard
    seat seat0 keyboard_grouping none

    # Sway does not read the xorg keyboard config, so mirror it here
    input * {
      xkb_layout ${config.services.xserver.xkb.layout}
      xkb_options ${config.services.xserver.xkb.options}
    }

    input type:touchpad {
      # libinput ships tap-to-click off; sway does not turn it on for you
      tap enabled
      # finger tap to click: 1 finger left, 2 fingers right, 3 fingers middle.
      tap_button_map lrm
      # suppress the touchpad briefly after each keystroke
      dwt enabled
    }

    bindsym XF86AudioLowerVolume exec ${noctalia} msg volume-down
    bindsym XF86AudioRaiseVolume exec ${noctalia} msg volume-up
    bindsym XF86AudioMute exec ${noctalia} msg volume-mute
    bindsym XF86AudioMicMute exec ${noctalia} msg mic-mute
    bindsym XF86MonBrightnessDown exec ${noctalia} msg brightness-down
    bindsym XF86MonBrightnessUp exec ${noctalia} msg brightness-up
    bindsym XF86AudioPlay exec ${noctalia} msg media toggle
    bindsym XF86AudioPause exec ${noctalia} msg media toggle
    bindsym XF86AudioNext exec ${noctalia} msg media next
    bindsym XF86AudioPrev exec ${noctalia} msg media previous

    bindsym --no-repeat $mod+o exec ${noctalia} msg panel-toggle session

    # Application shortcuts
    bindsym --no-repeat $mod+t exec ${pkgs.alacritty}/bin/alacritty
    bindsym --no-warn --no-repeat $mod+Return exec ${pkgs.alacritty}/bin/alacritty
    bindsym --no-warn --no-repeat $mod+b exec ${zen}
    bindsym --no-repeat $mod+c exec ${pkgs.gnome-calculator}/bin/gnome-calculator
    bindsym --no-repeat XF86Calculator exec ${pkgs.gnome-calculator}/bin/gnome-calculator
    # $mod+b was the horizontal split; keep it reachable under Shift.
    bindsym $mod+Shift+b splith

    bindsym --no-warn --no-repeat $mod+d exec ${config.programs.noctalia.package}/bin/noctalia msg panel-toggle launcher
    bindsym --no-repeat --release Super_L exec ${config.programs.noctalia.package}/bin/noctalia msg panel-toggle launcher
  '';

  programs = {
    sway = {
      enable = true;
      wrapperFeatures.gtk = true;
      # Override default list
      extraPackages = with pkgs; [
        grim
      ];
    };
    # Wayland shell: bar, launcher, notifications, polkit agent, OSDs
    noctalia = {
      enable = true;
      systemd.enable = true;
      # NetworkManager, bluetooth, UPower and a power profile daemon
      recommendedServices.enable = true;
    };
  };

  # Screen sharing fixup
  systemd.user.services.noctalia.environment = {
    XDG_SESSION_TYPE = "wayland";
    XDG_CURRENT_DESKTOP = "sway";
  };

  xdg.portal.wlr.settings.screencast = {
    chooser_type = "simple";
    chooser_cmd = "${pkgs.slurp}/bin/slurp -f %o -or";
  };

  nixpkgs.config.allowUnfree = true;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  networking = {
    hostName = hostname;
    networkmanager.enable = true;
  };

  services = {
    # Use Wayland
    xserver = {
      enable = false;
      # Keyboard layout
      xkb = {
        layout = "us";
        options = "caps:escape_shifted_compose,compose:ralt";
      };
    };

    gnome.gnome-keyring.enable = true;

    # Enable CUPS to print documents.
    printing.enable = true;
    # Enable sound with pipewire
    pulseaudio.enable = false;
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };
  };
  security.rtkit.enable = true;
}
