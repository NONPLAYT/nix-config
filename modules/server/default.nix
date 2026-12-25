{ pkgs, lib, inputs, ... }:

{
  imports = [
    inputs.sops-nix.nixosModules.sops
    ../common
    ../../secrets
    ../../proxy
  ];

  services.qemuGuest.enable = lib.mkDefault true;
  services.journald.settings.Journal.SystemMaxUse = "500M";

  networking = {
    domain = "bxteam.org";
    enableIPv6 = lib.mkDefault false;
    firewall.enable = lib.mkDefault true;
    firewall.allowedTCPPorts = [ 2022 ];
    dhcpcd.enable = lib.mkDefault false;
  };

  zramSwap.enable = true;
  boot = {
    kernelModules = [ "tcp_bbr" ];
    kernel.sysctl = {
      "net.core.netdev_max_backlog" = 5000;
      "net.core.default_qdisc" = "fq";
      "net.ipv4.tcp_congestion_control" = "bbr";
    };
  };

  programs.ssh.extraConfig = ''
    Host *
      ForwardAgent no
      AddKeysToAgent 30m
      Compression no
      ServerAliveInterval 0
      ServerAliveCountMax 3
      HashKnownHosts no
      UserKnownHostsFile ~/.ssh/known_hosts
      ControlMaster no
      ControlPath ~/.ssh/master-%r@%n:%p
      ControlPersist no
      IdentityFile ~/.ssh/multi.key
  '';

  environment = {
    systemPackages = with pkgs; [
      curl
      wget
      gh
      dig
      eza
      age
      sops
      mtr
      jq
      file
      nitch
    ];

    variables = {
      EDITOR = "nano";
      VISUAL = "nano";
      GIT_ASKPASS = "";
    };
  };

  users.users.root = {
    shell = pkgs.zsh;
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIM2y5ojFwo0p78rZgc3S31h7CyIdCyWOO9xcajs51m7F bxteam.org"
    ];
  };
  services.getty.autologinUser = "root";
  security.pam.services.login.rules.session.lastlog.enable = lib.mkForce false;

  nix = {
    channel.enable = false;
    settings.nix-path = [ "nixpkgs=flake:nixpkgs" ];
  };
}
