{ inputs, ... }:

{
  imports = [ inputs.luciole.homeModules.default ];

  programs.luciole = {
    enable = true;
    settings.browser = {
      terminal_command = "kitty";
      remember_folder_views = true;
      date_format = "friendly";
    };
  };
}
