set shell := ["zsh", "-uc"]

hostname := "Key5n-MacBook-Pro"

[macos]
switch:
  just darwin

[linux]
switch:
  if [[ -r /proc/sys/kernel/osrelease ]] && grep -qi microsoft /proc/sys/kernel/osrelease; then just wsl; else just nixos; fi


darwin:
  nix build .#darwinConfigurations.{{hostname}}.system --extra-experimental-features 'nix-command flakes' --show-trace
  sudo ./result/sw/bin/darwin-rebuild switch --flake .#{{hostname}}

nixos:
  sudo nixos-rebuild switch --flake ~/dotfiles-nix#nixos-desktop

wsl:
  sudo nixos-rebuild switch --flake ~/dotfiles-nix#nixos-wsl

lab:
  sudo nixos-rebuild switch --flake ~/dotfiles-nix#nixos-lab

# Build, copy, and activate the standalone Ubuntu Home Manager generation.
ubuntu ubuntu_host="ubuntu-host":
  #!/usr/bin/env bash
  set -euo pipefail
  ubuntu_host={{quote(ubuntu_host)}}
  data_dir="$HOME/nix-custom"
  store_dir="/home/cmt14098/nix-custom/store"
  mkdir -p "$data_dir"

  export NIX_CONFIG="store = local?store=$store_dir&real=$data_dir/store&state=$data_dir/state&log=$data_dir/log
  sandbox = true
  sandbox-fallback = false
  experimental-features = nix-command flakes"

  generation=$(nix build --max-jobs 8 --cores 4 \
    --out-link "$data_dir/ubuntu-generation" --print-out-paths \
    .#homeConfigurations.cmt14098.activationPackage)
  cache_dir=$(mktemp -d "$data_dir/ubuntu-cache.XXXXXXXX")
  nix copy --to "file://$cache_dir?store=$store_dir" "$generation"

  ssh "$ubuntu_host" 'mkdir -p "$HOME/nix-custom"'
  scp -r "$cache_dir" "$ubuntu_host:nix-custom/"
  ssh "$ubuntu_host" sh -s -- "$generation" "${cache_dir##*/}" <<'EOF'
  set -eu
  data_dir="$HOME/nix-custom"
  export PATH="$HOME/opt/nix-2.35.6:$PATH"
  export NIX_CONFIG="store = local?store=$data_dir/store&state=$data_dir/state&log=$data_dir/log
  sandbox = false
  experimental-features = nix-command flakes"
  nix copy --from "file://$data_dir/$2?store=$data_dir/store" --no-check-sigs "$1"
  "$1/activate"
  EOF
  printf 'Temporary caches: %s and %s:nix-custom/%s\n' "$cache_dir" "$ubuntu_host" "${cache_dir##*/}"

test:
  sudo nixos-rebuild test --flake ~/dotfiles-nix#nixos-desktop

list-generations:
  nixos-rebuild list-generations

update:
  nix flake update

format:
  nix fmt
