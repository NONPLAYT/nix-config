{
  services = {
    ssh-agent.enable = true;

    gnome-keyring = {
      enable = true;
      components = [ "secrets" ];
    };

    blueman-applet.enable = false;
  };
}
