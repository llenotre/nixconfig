{ username, ... }:
{
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit username; };
    backupFileExtension = "hm-bak";

    users.${username} = {
      home.stateVersion = "26.05";

      xdg.configFile."noctalia/brightness.toml".text = ''
        [brightness]
        enable_ddcutil = true
      '';

      services.flameshot.enable = true;

      programs.alacritty = {
        enable = true;
        settings.font = {
          normal.family = "Maple Mono NF";
          size = 15;
        };
      };

      programs.git = {
        enable = true;
        settings = {
          user.name = "llenotre";
          push.autoSetupRemote = true;
        };
      };
    };
  };
}
