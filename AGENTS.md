# config

Nix flake config for Kieran's Macs (nix-darwin) and NixOS homeserver/personal devices

Repo must live at `~/config`

`hosts/<name>/default.nix` backs the matching flake output

`rebuild` rebuilds the current host. Verify first with `nix build .#darwinConfigurations.<host>.system` or `nix build .#nixosConfigurations.<host>.config.system.build.toplevel` (hosts: kieran-m4pro, kieran-work, homeserver)

The flake only sees git-tracked files, so `git add` new files before building

Dotfiles under `dotfiles/` are symlinked from the live checkout, so edits apply without a rebuild (`dotfiles/base` shared, later overlays win)

Secrets are committed age files; access is declared in `secrets/agenix-rules.nix` and each host's post-quantum public key lives in `secrets/keys/<host>.pub`

Do not write comments - no explanations, section headers, rationale, or narration in code, config, or scripts

A comment is allowed only for critical, non-obvious information that cannot be expressed in code, and must be a single line with no trailing period
