{ config, pkgs, ... }:
let
dataPath = "/var/lib/obsidian";
backupPath = "/zstorage/internal-backups/obsidian/";
serviceName = "couchdb";
in
{

  # Import the needed secrets
  sops = {
    secrets = {
      "couchdb/admin-password" = {
        sopsFile = ../secrets.yaml;
      };
    };
    templates."couchdb-admins.ini" = {
      owner = config.services.couchdb.user;
      group = config.services.couchdb.group;
      content = ''
      [admins]
      admin = ${config.sops.placeholder."couchdb/admin-password"}
      '';
    };
  };

  services.couchdb = {
    enable = true;
    databaseDir = dataPath;
    extraConfigFiles = [
      config.sops.templates."couchdb-admins.ini".path
    ];
  };

  reverseProxy.hosts.couchdb.httpPort = config.services.couchdb.port;

  systemd.services.obsidian-couchdb-backup = {
    description = "Backup obsidian couchdb with service stop/start";

    serviceConfig = {
      Type = "oneshot";
    };

    script = ''
    set -euo pipefail

    cleanup() {
      echo "Restarting service..."
      systemctl start ${serviceName}
    }

    trap cleanup EXIT

    echo "Stopping service..."
    systemctl stop ${serviceName}
    sleep 10s

    echo "Running backup..."
    mkdir -p ${backupPath}
    ${pkgs.rsync}/bin/rsync -a --delete ${dataPath}/ ${backupPath}

    echo "Backup done."
    '';
  };

  systemd.timers.obsidian-couchdb-backup = {
    description = "Periodic obsidian-couchdb backup";

    wantedBy = [ "timers.target" ];

    timerConfig = {
      OnCalendar = "*-*-* 02:01:00";
      Unit = "obsidian-couchdb-backup.service";
    };
  };

  backup-offsite-raspi5.job.obsidian-couchdb = {
    paths = [
      backupPath
    ];
  };

}
