let
  key = host: builtins.replaceStrings [ "\n" ] [ "" ] (builtins.readFile ./keys/${host}.pub);

  editors = [ "kieran-m4pro" ];

  unique = list: builtins.attrNames (builtins.listToAttrs (map (k: { name = k; value = null; }) list));

  homeserver = [ "homeserver" ];
  personal = [ "kieran-m4pro" ] ++ homeserver;
  all = [ "kieran-work" ] ++ personal;

  secretHosts = {
    "github-token" = all;
    "openrouter-personal" = personal;

    "openrouter-chat" = homeserver;
    "openrouter-norish" = homeserver;
    "openrouter-homeserver-generic" = homeserver;
    "cloudflare-api-key" = homeserver;
    "pocket-id-encryption-key" = homeserver;
    "aurral-oidc-client-secret" = homeserver;
    "slskd-password" = homeserver;
    "admin-apps-oidc-client-secret" = homeserver;
    "immich-db-pass" = homeserver;
    "simple-gym-db-pass" = homeserver;
    "simple-gym-auth-secret" = homeserver;
    "simple-gym-zero-admin-password" = homeserver;
    "simple-gym-oidc-client-secret" = homeserver;
    "paperless-oidc-client-secret" = homeserver;
    "paperless-secret-key" = homeserver;
    "profilarr-oidc-client-secret" = homeserver;
    "paseo-password" = homeserver;
    "hoser-shop-api-secret" = homeserver;
    "open-webui-oidc-client-secret" = homeserver;
    "open-webui-secret-key" = homeserver;
    "stacky-oidc-client-secret" = homeserver;
    "simple-transfer-oidc-client-secret" = homeserver;
    "simple-transfer-auth-secret" = homeserver;
    "norish-oidc-client-secret" = homeserver;
    "norish-master-key" = homeserver;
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
    publicKeys = map key (unique (secretHosts.${name} ++ editors));
  };
}) (builtins.attrNames secretHosts))
