let
  keys = {
    kieran-mac = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICQzXCHZhk/rHUSLI8+E5lNM3O1ZoZWUjyOPZG7Ivb5u kieran@Mac-2.lan";
    kieran-nixos = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEG2TpITPEazCINcPbeY6zndBWAoZRNSfRD9rhWI96iu kieran@nixos";
    kieran-work = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKH56JrMAb3Tke2I1Oj1trLEnKwhb4IZDg6eClVQ3NyQ kieran@kieran-work.lan";
    homeserver-host = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAcM3fGjT0HJ2ApA0m/6oyFJV9HBJk/9JzhB3P0IVdOu root@homeserver";
  };

  hostIdentities = {
    kieran-m4pro = keys.kieran-mac;
    kieran-nixos-vm = keys.kieran-mac;
    kieran-work = keys.kieran-work;
    homeserver = keys.homeserver-host;
  };

  editors = [ keys.kieran-nixos keys.kieran-mac ];

  unique = list: builtins.attrNames (builtins.listToAttrs (map (k: { name = k; value = null; }) list));

  personal = [ "kieran-m4pro" "kieran-nixos-vm" "homeserver" ];
  all = [ "kieran-work" ] ++ personal;

  secretHosts = {
    "github-token" = all;
    "openrouter-api-key" = personal;

    "cloudflare-api-key" = personal;
    "pocket-id-encryption-key" = personal;
    "aurral-oidc-client-secret" = personal;
    "admin-apps-oidc-client-secret" = personal;
    "immich-db-pass" = personal;
    "simple-gym-pass" = personal;
    "simple-gym-oidc-client-secret" = personal;
    "paperless-oidc-client-secret" = personal;
    "profilarr-oidc-client-secret" = personal;
    "paseo-password" = personal;
    "hoser-shop-api-secret" = personal;
    "open-webui-oidc-client-secret" = personal;
    "stacky-oidc-client-secret" = personal;
    "simple-transfer-oidc-client-secret" = personal;
    "norish-oidc-client-secret" = personal;
    "karakeep-oidc-client-secret" = personal;
    "karakeep-nextauth-secret" = personal;
    "karakeep-meili-master-key" = personal;
    "restic-b2-env" = personal;
    "restic-repo-password" = personal;
  };
in
builtins.listToAttrs (map (name: {
  name = "${name}.age";
  value = {
    hosts = secretHosts.${name};
    publicKeys = unique (map (h: hostIdentities.${h}) secretHosts.${name} ++ editors);
  };
}) (builtins.attrNames secretHosts))
