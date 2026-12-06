# Declares the sops-nix secret keys and renders the per-container env files the
# Quadlet units read. Values live in the private sops-files repo (flake input
# `secrets`) and are only ever decrypted into tmpfs; see docs/SECRETS.md.
{ config, secrets, ... }:

let
  ph = config.sops.placeholder;
in
{
  sops = {
    defaultSopsFile = "${secrets}/homelab.yaml";
    age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];

    secrets = {
      cloudflare_api_token = { };

      copyparty_angel_password = { };

      gotify_db_database_name = { };
      gotify_db_username = { };
      gotify_db_password = { };
      gotify_admin_user = { };
      gotify_admin_password = { };

      immich_db_database_name = { };
      immich_db_username = { };
      immich_db_password = { };

      paperless_db_database_name = { };
      paperless_db_username = { };
      paperless_db_password = { };
      paperless_secret_key = { };

      restic_aws_access_key_id = { };
      restic_aws_secret_access_key = { };
      restic_repository = { };
      restic_password = { };

      vaultwarden_admin_token = { };
    };

    # One template per file a Quadlet unit reads (EnvironmentFile= or a mounted
    # config). The left-hand names are what each container expects.
    templates = {
      "caddy.env".content = ''
        CLOUDFLARE_API_TOKEN=${ph.cloudflare_api_token}
      '';

      # copyparty reads accounts from a config file, not env vars; it runs as admin.
      "copyparty-accounts.conf" = {
        owner = "admin";
        content = ''
          [accounts]
            angel: ${ph.copyparty_angel_password}
        '';
      };

      "gotify-database.env".content = ''
        POSTGRES_DB=${ph.gotify_db_database_name}
        POSTGRES_USER=${ph.gotify_db_username}
        POSTGRES_PASSWORD=${ph.gotify_db_password}
      '';
      # gotify wants its database settings as a single DSN string.
      "gotify.env".content = ''
        GOTIFY_DEFAULTUSER_NAME=${ph.gotify_admin_user}
        GOTIFY_DEFAULTUSER_PASS=${ph.gotify_admin_password}
        GOTIFY_DATABASE_CONNECTION=host=gotify-database port=5432 user=${ph.gotify_db_username} dbname=${ph.gotify_db_database_name} password=${ph.gotify_db_password}
      '';

      "immich-database.env".content = ''
        POSTGRES_DB=${ph.immich_db_database_name}
        POSTGRES_USER=${ph.immich_db_username}
        POSTGRES_PASSWORD=${ph.immich_db_password}
      '';
      "immich-server.env".content = ''
        DB_PASSWORD=${ph.immich_db_password}
      '';

      "paperless-database.env".content = ''
        POSTGRES_DB=${ph.paperless_db_database_name}
        POSTGRES_USER=${ph.paperless_db_username}
        POSTGRES_PASSWORD=${ph.paperless_db_password}
      '';
      "paperless-webserver.env".content = ''
        PAPERLESS_DBPASS=${ph.paperless_db_password}
        PAPERLESS_SECRET_KEY=${ph.paperless_secret_key}
      '';

      "restic.env".content = ''
        AWS_ACCESS_KEY_ID=${ph.restic_aws_access_key_id}
        AWS_SECRET_ACCESS_KEY=${ph.restic_aws_secret_access_key}
        RESTIC_REPOSITORY=${ph.restic_repository}
        RESTIC_PASSWORD=${ph.restic_password}
      '';

      "vaultwarden.env".content = ''
        ADMIN_TOKEN=${ph.vaultwarden_admin_token}
      '';
    };
  };
}
