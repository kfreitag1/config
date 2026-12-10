{ config, pkgs, lib, ... }:

let
  repoRoot = "${config.users.users.${config.kieran.primaryUser}.home}/config";

  dumpDir = "/mnt/cache/backup-dumps";

  docker = "${pkgs.docker}/bin/docker";
  gzip = "${pkgs.gzip}/bin/gzip";
  sqlite = "${pkgs.sqlite}/bin/sqlite3";

  # Produces consistent DB snapshots under ${dumpDir}
  # Uses redirect-then-gzip (not a pipe) so `set -eu` reliably catches dump
  # failures regardless of whether the runner is bash or sh
  backupPrepareCommand = ''
    set -eu
    rm -rf ${dumpDir}
    mkdir -p ${dumpDir}

    # --- PostgreSQL (immich) ---
    ${docker} exec immich_postgres pg_dumpall -U postgres --clean --if-exists > ${dumpDir}/immich-pg.sql
    ${gzip} -f ${dumpDir}/immich-pg.sql

    # --- PostgreSQL (simple-gym) ---
    ${docker} exec simple-gym-postgres-1 pg_dumpall -U gym --clean --if-exists > ${dumpDir}/simple-gym-pg.sql
    ${gzip} -f ${dumpDir}/simple-gym-pg.sql

    # --- Embedded MariaDB (uptime-kuma) ---
    ${docker} exec uptime-kuma sh -c 'mariadb-dump --socket=/app/data/run/mariadb.sock --single-transaction --databases kuma' > ${dumpDir}/uptime-kuma-mariadb.sql
    ${gzip} -f ${dumpDir}/uptime-kuma-mariadb.sql

    # --- PostgreSQL (bookorbit) ---
    ${docker} exec bookorbit-db sh -c 'pg_dumpall -U "$POSTGRES_USER" --clean --if-exists' > ${dumpDir}/bookorbit-pg.sql
    ${gzip} -f ${dumpDir}/bookorbit-pg.sql

    # --- PostgreSQL (norish) ---
    ${docker} exec norish-postgres pg_dumpall -U postgres --clean --if-exists > ${dumpDir}/norish-pg.sql
    ${gzip} -f ${dumpDir}/norish-pg.sql

    # --- SQLite (consistent online .backup) ---
    ${sqlite} ${repoRoot}/hosts/homeserver/docker/paperless/data/db.sqlite3 ".backup ${dumpDir}/paperless.db"
    ${sqlite} ${repoRoot}/hosts/homeserver/docker/pocket-id/data/pocket-id.db ".backup ${dumpDir}/pocket-id.db"
    ${sqlite} ${repoRoot}/hosts/homeserver/docker/open-web-ui/data/webui.db ".backup ${dumpDir}/open-web-ui.db"
    ${sqlite} ${repoRoot}/hosts/homeserver/docker/hoser-shop-admin/data/sessions.sqlite ".backup ${dumpDir}/hoser-shop-sessions.db"
    ${sqlite} ${repoRoot}/hosts/homeserver/docker/jellyfin/jellyfin/config/data/jellyfin.db ".backup ${dumpDir}/jellyfin.db"
    ${sqlite} ${repoRoot}/hosts/homeserver/docker/arr/sonarr/config/sonarr.db ".backup ${dumpDir}/arr-sonarr.db"
    ${sqlite} ${repoRoot}/hosts/homeserver/docker/arr/radarr/config/radarr.db ".backup ${dumpDir}/arr-radarr.db"
    ${sqlite} ${repoRoot}/hosts/homeserver/docker/aurral/config/aurral.db ".backup ${dumpDir}/aurral.db"
    ${sqlite} ${repoRoot}/hosts/homeserver/docker/karakeep/data/db.sqlite ".backup ${dumpDir}/karakeep.db"
    ${sqlite} ${repoRoot}/hosts/homeserver/docker/arr/bazarr/config/db/bazarr.db ".backup ${dumpDir}/arr-bazarr.db"
    ${sqlite} ${repoRoot}/hosts/homeserver/docker/arr/prowlarr/config/prowlarr.db ".backup ${dumpDir}/arr-prowlarr.db"
    ${sqlite} ${repoRoot}/hosts/homeserver/docker/simple-transfer/data/db/app.sqlite ".backup ${dumpDir}/simple-transfer.db"
  '';

  backupCleanupCommand = ''
    rm -rf ${dumpDir}
  '';
in
{
  services.restic.backups.full = {
    initialize = true;
    repository = "b2:kieran-freitag-home-server-backup:restic";
    passwordFile = config.age.secrets.restic-repo-password.path;
    environmentFile = config.age.secrets.restic-b2-env.path;
    timerConfig = {
      OnCalendar = "*-*-* 03:00:00";
      Persistent = true;
      RandomizedDelaySec = "30m";
    };
    paths = [ "${repoRoot}" "/mnt/storage" dumpDir ];
    exclude = [
      # config repo
      "${repoRoot}/.git"

      # regenerable docker app data
      "${repoRoot}/hosts/homeserver/docker/open-web-ui/data/cache"
      "${repoRoot}/hosts/homeserver/docker/jellyfin/jellyfin/config/metadata"
      "${repoRoot}/hosts/homeserver/docker/jellyfin/jellyfin/config/data/trickplay"
      "${repoRoot}/hosts/homeserver/docker/jellyfin/jellyfin/config/data/subtitles"
      "${repoRoot}/hosts/homeserver/docker/jellyfin/jellyfin/config/log"
      "${repoRoot}/hosts/homeserver/docker/arr/*/config/logs"
      "${repoRoot}/hosts/homeserver/docker/arr/*/config/Backups"
      "${repoRoot}/hosts/homeserver/docker/arr/*/config/MediaCover"
      "${repoRoot}/hosts/homeserver/docker/bookorbit/data/app/.kepub-cache"
      "${repoRoot}/hosts/homeserver/docker/bookorbit/data/app/covers"
      "${repoRoot}/hosts/homeserver/docker/paseo/data/.paseo/models"
      "${repoRoot}/hosts/homeserver/docker/paseo/data/.paseo/*.log"
      "${repoRoot}/hosts/homeserver/docker/profilarr/config/backups"

      # live database data
      "${repoRoot}/hosts/homeserver/docker/immich/postgres"
      "${repoRoot}/hosts/homeserver/docker/simple-gym/data"
      "${repoRoot}/hosts/homeserver/docker/uptime-kuma/data/mariadb"
      "${repoRoot}/hosts/homeserver/docker/bookorbit/data/postgres"
      "${repoRoot}/hosts/homeserver/docker/norish/postgres"
      "${repoRoot}/hosts/homeserver/docker/norish/redis"
      "${repoRoot}/hosts/homeserver/docker/arr/**/*.db*"
      "${repoRoot}/hosts/homeserver/docker/karakeep/data/db.sqlite*"
      "${repoRoot}/hosts/homeserver/docker/paperless/data/db.sqlite3*"
      "${repoRoot}/hosts/homeserver/docker/pocket-id/data/pocket-id.db*"
      "${repoRoot}/hosts/homeserver/docker/simple-transfer/data/db"
      "${repoRoot}/hosts/homeserver/docker/open-web-ui/data/webui.db*"
      "${repoRoot}/hosts/homeserver/docker/hoser-shop-admin/data/sessions.sqlite*"
      "${repoRoot}/hosts/homeserver/docker/jellyfin/jellyfin/config/data/jellyfin.db*"

      # large regenerable media
      "/mnt/storage/media/movies"
      "/mnt/storage/media/tv"
      "/mnt/storage/media/usenet"

      # slskd download staging; aurral moves imported tracks out to
      # /mnt/storage/media/music/downloads/aurral, so anything left here is
      # either already duplicated in the library or an incomplete transfer
      "/mnt/storage/media/music/downloads/slskd"
    ];
    pruneOpts = [
      "--keep-daily 7"
      "--keep-weekly 4"
      "--keep-monthly 3"
      "--keep-yearly 1"
    ];
    runCheck = true;
    progressFps = 1; # one progress line/sec to journald (default is silent in non-TTY)
    extraBackupArgs = [ "--tag=homeserver" ];
    inherit backupPrepareCommand backupCleanupCommand;
  };

  # Fail loudly (rather than backing up empty mountpoints) if the storage or
  # cache pools aren't mounted. The restic module already adds
  # network-online.target; list attrs merge, so this appends to `after`.
  systemd.services.restic-backups-full = {
    after = [ "mnt-storage.mount" "mnt-cache.mount" ];
    requires = [ "mnt-storage.mount" "mnt-cache.mount" ];
  };
}
