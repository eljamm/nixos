{
  config,
  pkgs,
  lib,
  ...
}:

let
  cfg = config.services.firefly-iii;
  cfgImporter = config.services.firefly-iii-data-importer;
in

{
  services.firefly-iii = {
    enable = true;
    enableNginx = true;

    virtualHost = "firefly.localhost";

    settings = {
      APP_KEY_FILE = "/run/credentials/firefly-iii-setup.service/firefly_appkey";
      APP_URL = "http://firefly.localhost:28982";
    };
  };

  systemd.services.firefly-iii-setup.serviceConfig.LoadCredential =
    "firefly_appkey:/etc/credstore/firefly-iii-appkey.secret";

  services.firefly-iii-data-importer = {
    enable = true;
    enableNginx = true;

    virtualHost = "firefly-importer.localhost";

    settings = {
      FIREFLY_III_URL = cfg.settings.APP_URL;
      FIREFLY_III_ACCESS_TOKEN_FILE = "/etc/firefly-token";
    };
  };

  services.nginx = {
    enable = true;

    virtualHosts.${cfg.virtualHost} = {
      listen = [
        {
          addr = "0.0.0.0";
          port = 28982;
        }
      ];
    };

    virtualHosts.${cfgImporter.virtualHost} = {
      listen = [
        {
          addr = "0.0.0.0";
          port = 28983;
        }
      ];
    };
  };

  networking.hosts = {
    "127.0.0.1" = [
      cfg.virtualHost
      cfgImporter.virtualHost
    ];
  };

  # Recovery steps, where `<ts>` is the timestamp:
  #
  # ```
  # systemctl stop phpfpm-firefly-iii.service
  #
  # rm -f /var/lib/firefly-iii/storage/database/database.sqlite{,-wal,-shm}
  #
  # install -o firefly-iii -g firefly-iii -m 0600 \
  #   /var/backup/firefly-iii/firefly-iii-database-<ts>.sqlite \
  #   /var/lib/firefly-iii/storage/database/database.sqlite
  #
  # tar -xzf /var/backup/firefly-iii/firefly-iii-storage-<ts>.tar.gz \
  #   -C /var/lib/firefly-iii/storage
  #
  # systemctl start phpfpm-firefly-iii.service
  # ```
  systemd.services.firefly-iii-backup = {
    description = "Firefly III backup";

    serviceConfig = {
      UMask = "0077";
      PrivateTmp = true;
      ProtectHome = true;
      ProtectClock = true;
      NoNewPrivileges = true;
    };

    path = with pkgs; [
      coreutils
      sqlite
      gnutar
    ];

    script = ''
      set -euo pipefail

      backupDir="/var/backup/firefly-iii"
      timestamp=$(date +%Y%m%d-%H%M%S)

      # create the dir already 0700 so the dumps are never world-readable
      install -d -m 0700 "$backupDir"

      sqlite3 \
        "${cfg.dataDir}/storage/database/database.sqlite" \
        ".backup '$backupDir/firefly-iii-database-$timestamp.sqlite'"

      # attachments (storage/upload) + exports + oauth keypair; the DB is
      # already covered by the dump above, and framework/logs are regenerable
      tar \
        -c \
        -I ${lib.getExe pkgs.gzip} \
        -f "$backupDir/firefly-iii-storage-$timestamp.tar.gz" \
        -C "${cfg.dataDir}/storage" \
        --exclude=database --exclude=framework --exclude=logs \
        .

      ${lib.optionalString cfgImporter.enable ''
        ${lib.getExe' pkgs.gnutar "tar"}  \
          -c \
          -I ${lib.getExe pkgs.gzip} \
          -f "$backupDir/firefly-iii-data-importer-$timestamp.tar.gz" \
          -C "${cfgImporter.dataDir}/storage" \
          configurations import-jobs
      ''}

      fd \
        -g "firefly-iii-*" \
        "$backupDir" \
        --changed-before '30d' \
        -X rm
    '';

    startAt = "*-*-* 03:30:00";
  };

  systemd.timers.firefly-iii-backup.timerConfig = {
    Persistent = true;
    RandomizedDelaySec = "15min";
  };
}
