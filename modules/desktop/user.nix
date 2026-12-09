{ pkgs, inputs, host, ... }:

{
  users.users.nonplay = {
    isNormalUser = true;
    shell = pkgs.zsh;
    hashedPassword = "$y$j9T$SuNlLbWK7o/PibPPzl83M/$o3QpZXjLJGtd2N2JoFdCvWJ8agow8eGxOznzHJjq0K5";
    extraGroups = [
      "wheel"
      "networkmanager"
      "audio"
      "video"
      "input"
      "dialout"
      "lp"
      "scanner"
    ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIM2y5ojFwo0p78rZgc3S31h7CyIdCyWOO9xcajs51m7F bxteam.org"
    ];
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "hm-backup";
    extraSpecialArgs = { inherit inputs host; };
    users.nonplay = {
      imports = [ ../../users/nonplay ];
      home.file.".uxplayrc".text = "p\n";
    };
  };
  systemd.tmpfiles.rules = [
    "d /etc/nixos 0755 nonplay users - -"
  ];
}
