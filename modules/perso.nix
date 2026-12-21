{ pkgs, username, ... }:
{
  home-manager.users.${username} = {
    programs.git.settings.user.email = "llenotre@proton.me";
  };

  users.users.${username}.packages = with pkgs; [
    # Hardware design
    blender
    kicad
    openems
  ];
}
