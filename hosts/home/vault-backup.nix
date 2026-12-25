{ config, pkgs, ... }:

let
  dir = "/ext/Backups/vaultwarden";
in
{
  programs.ssh.knownHosts.pi.publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKcR+8Pv9LxHDWVfWKYgKoeEhv6S1re6Ev+Po/grTxuI";

  systemd = {
    timers.vault-backup = {
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnBootSec = "2min";
        OnUnitActiveSec = "1d";
      };
    };

    services.vault-backup = {
      description = "copy vaultwarden from the pi to the external disk";
      unitConfig.RequiresMountsFor = dir;
      path = [ pkgs.gnutar pkgs.gzip pkgs.openssh pkgs.sqlite ];
      serviceConfig = {
        Type = "oneshot";
        PrivateTmp = true;
        Restart = "on-failure";
        RestartSec = "5min";
      };
      startLimitIntervalSec = 3600;
      startLimitBurst = 5;
      script = ''
        set -euo pipefail
        mountpoint -q /ext
        work=$(mktemp -d)

        for host in 10.20.0.2 192.168.1.100; do
          if ssh -p 2022 -o BatchMode=yes -o ConnectTimeout=10 -o HostKeyAlias=pi \
            -o IdentitiesOnly=yes -i ${config.sops.secrets."home/ssh/key".path} "root@$host" \
            'systemctl start backup-vaultwarden.service && tar -C /var/backup/vaultwarden --exclude=./icon_cache --exclude=./tmp -cz .' \
            > "$work/vault.tar.gz"; then
            ok=1
            break
          fi
        done
        [ -n "''${ok:-}" ]

        mkdir "$work/check"
        tar -C "$work/check" -xzf "$work/vault.tar.gz"
        [ "$(sqlite3 "$work/check/db.sqlite3" 'pragma integrity_check')" = ok ]

        mkdir -p ${dir}
        name=${dir}/$(date +%Y-%m-%d_%H-%M-%S).tar.gz
        cp "$work/vault.tar.gz" "$name.part"
        sync "$name.part"
        mv "$name.part" "$name"
        ls -1 ${dir}/*.tar.gz | head -n -30 | xargs -r rm --
      '';
    };
  };
}
