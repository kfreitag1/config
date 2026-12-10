{ config, pkgs, lib, ... }:

{
  # VSCode compatibility
  programs.nix-ld.enable = true;

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages_latest;

  fileSystems = {
    # Adding new drive
    # Drive infos:  $ lsblk -f
    # Format drive: $ sudo mkfs.ext4 -L dataX /dev/XXX

    "/mnt/disk1" = {
      device = "/dev/disk/by-uuid/f2061751-479b-4703-a93e-13db54ff5713";
      fsType = "ext4";
      options = [ "defaults" "nofail" ];
    };

    "/mnt/cache" = {
      device = "/dev/disk/by-uuid/ed80a085-8429-43e2-ad5e-1e0ccdbfa508";
      fsType = "xfs";
      options = [ "defaults" "nofail" ];
    };

    "/mnt/storage" = {
      device = "/mnt/disk*";
      fsType = "fuse.mergerfs";
      depends = [ "/mnt/disk1" ];
      options = [
        "defaults"
        "allow_other"
        "use_ino"
        "cache.files=partial"
        "dropcacheonclose=true"
        "category.create=mfs"
        "fsname=mergerfs"
        "nofail"
      ];
    };
  };
  # TODO: Get a parity drive and set up SnapRAID

  services.samba = {
    enable = true;
    openFirewall = true;

    settings = {
      global = {
        "workgroup" = "WORKGROUP";
        "server string" = "rhodhouse-server";
        "netbios name" = "rhodhouse-server";
        "security" = "user";

        "vfs objects" = "fruit streams_xattr";
        "fruit:metadata" = "stream";
        "fruit:model" = "MacSamba";
        "fruit:posix_rename" = "yes";
        "fruit:veto_appledouble" = "no";
        "fruit:wipe_intentionally_left_blank_rfork" = "yes";
        "fruit:delete_empty_adfiles" = "yes";
      };

      all = {
        "path" = "/mnt/storage";
        "browseable" = "yes";
        "read only" = "no";
        "guest ok" = "no";
        "valid users" = config.kieran.primaryUser;
        "create mask" = "0644";
        "directory mask" = "0755";
      };

      storage = {
        "path" = "/mnt/storage/storage";
        "browseable" = "yes";
        "read only" = "no";
        "guest ok" = "no";
        "valid users" = config.kieran.primaryUser;
        "create mask" = "0644";
        "directory mask" = "0755";
      };

      timemachine = {
        "path" = "/mnt/storage/timemachine";
        "browseable" = "yes";
        "read only" = "no";
        "guest ok" = "no";
        "valid users" = config.kieran.primaryUser;
        "fruit:time machine" = "yes";
        "vfs objects" = "catia fruit streams_xattr";
      };
    };
  };

  services.samba-wsdd = {
    enable = true;
    openFirewall = true;
  };

  services.avahi = {
    enable = true;
    nssmdns4 = true;
    allowInterfaces = [ "enp3s0" ];
    publish = {
      enable = true;
      userServices = true;
    };
  };

  services.tailscale = {
    enable = true;
    openFirewall = true;
  };

  networking.hostName = "homeserver";
  networking.networkmanager.enable = true;

  time.timeZone = "America/Vancouver";
  i18n.defaultLocale = "en_CA.UTF-8";

  users.users.${config.kieran.primaryUser} = {
    isNormalUser = true;
    description = "Kieran Freitag";
    extraGroups = [ "networkmanager" "wheel" "docker" ];
    shell = pkgs.zsh;
  };

  security.sudo.wheelNeedsPassword = false;

  environment.systemPackages = with pkgs; [
    xfsprogs
    mergerfs
    mergerfs-tools
    sqlite
    radeontop
    postgresql
    vim
    go
    pi-coding-agent
    restic
    (pkgs.writeShellScriptBin "caddy-reload" ''
      caddy_container_id=$(${pkgs.docker}/bin/docker ps | ${pkgs.gnugrep}/bin/grep caddy | ${pkgs.gawk}/bin/awk '{print $1;}')
      ${pkgs.docker}/bin/docker exec $caddy_container_id caddy reload --config /etc/caddy/Caddyfile --adapter caddyfile
    '')
  ];

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 3d";
  };

  boot.loader.systemd-boot.configurationLimit = 3;

  environment.shellAliases = {
    rebuild = "sudo nixos-rebuild switch --impure --flake ~/config";
    update = "nix flake --extra-experimental-features \"nix-command flakes\" update --flake ~/config/flake.nix";
  };

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      Macs = [
        "hmac-sha2-512-etm@openssh.com"
        "hmac-sha2-256-etm@openssh.com"
        "umac-128-etm@openssh.com"
        "hmac-sha2-512"
        "hmac-sha2-256"
      ];
    };
  };

  networking.firewall.enable = true;
  networking.firewall.trustedInterfaces = [ "tailscale0" ];
  networking.firewall.allowedTCPPorts = [ 22 80 443 8123 21063 21064 50300 ];
  networking.firewall.allowedUDPPorts = [ 443 1212 5353 5540 49191 ];

  # Fix for sleepy matter devices like Ikea BILRESA buttons
  boot.kernel.sysctl."net.netfilter.nf_conntrack_udp_timeout_stream" = 3600;

  system.stateVersion = "25.05";
}
