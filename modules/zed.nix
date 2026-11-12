{ username, ... }:
{
  home-manager.users.${username} = {
    programs.zed-editor = {
      enable = true;
      mutableUserSettings = true;
      userSettings = {
        base_keymap = "JetBrains";
        vim_mode = true;
        inlay_hints.enabled = true;

        ui_font_size = 16;
        buffer_font_size = 15;
        theme = {
          mode = "system";
          light = "One Light";
          dark = "One Dark";
        };
        telemetry = {
          diagnostics = false;
          metrics = false;
        };
      };
    };
  };
}
