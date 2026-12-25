{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = {
      "*" = {
        ForwardAgent = false;
        AddKeysToAgent = "yes";
        Compression = false;
        ServerAliveInterval = 0;
        ServerAliveCountMax = 3;
        HashKnownHosts = false;
        UserKnownHostsFile = "~/.ssh/known_hosts";
        ControlMaster = "no";
        ControlPath = "~/.ssh/master-%r@%n:%p";
        ControlPersist = "no";
        IdentityFile = "/run/secrets/home/ssh/key";
        IdentitiesOnly = true;
      };
      "stockholm" = {
        HostName = "stockholm.bxteam.org";
        User = "root";
        Port = 2022;
      };
      "pi" = {
        HostName = "10.20.0.2";
        User = "root";
        Port = 2022;
      };
    };
  };
}
