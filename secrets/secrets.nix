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

  homeserver = [ "homeserver" ];
  personal = [ "kieran-m4pro" "kieran-nixos-vm" ] ++ homeserver;
  all = [ "kieran-work" ] ++ personal;

  secretHosts = {
    "github-token" = all;
    "openrouter-api-key" = personal;

    "cloudflare-api-key" = homeserver;
    "pocket-id-encryption-key" = homeserver;
    "aurral-oidc-client-secret" = homeserver;
    "admin-apps-oidc-client-secret" = homeserver;
    "immich-db-pass" = homeserver;
    "simple-gym-pass" = homeserver;
    "simple-gym-oidc-client-secret" = homeserver;
    "paperless-oidc-client-secret" = homeserver;
    "profilarr-oidc-client-secret" = homeserver;
    "paseo-password" = homeserver;
    "hoser-shop-api-secret" = homeserver;
    "open-webui-oidc-client-secret" = homeserver;
    "stacky-oidc-client-secret" = homeserver;
    "simple-transfer-oidc-client-secret" = homeserver;
    "norish-oidc-client-secret" = homeserver;
    "karakeep-oidc-client-secret" = homeserver;
    "karakeep-nextauth-secret" = homeserver;
    "karakeep-meili-master-key" = homeserver;
    "restic-b2-env" = homeserver;
    "restic-repo-password" = homeserver;
  };
in
builtins.listToAttrs (map (name: {
  name = "${name}.age";
  value = {
    hosts = secretHosts.${name};
    publicKeys = unique (map (h: hostIdentities.${h}) secretHosts.${name} ++ editors);
  };
}) (builtins.attrNames secretHosts))
