#!/usr/bin/env bash
set -euo pipefail

if [[ $(uname -sm) != 'Linux x86_64' ]]; then
  echo 'This script requires x86_64 Linux.' >&2
  exit 1
fi

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
version=2.35.6
install_dir="$HOME/opt/nix-$version"
nix_bin="$install_dir/nix"
data_dir="$HOME/nix-custom"

if [[ ! -x "$nix_bin" ]]; then
  build=355963781
  artifact="nix-static-x86_64-unknown-linux-musl-$version"
  url="https://hydra.nixos.org/build/$build/download/2/$artifact/bin/nix"
  sha256=81b932c7dff249f6d1a821e734005e4ae96ca5c559ab353eaba2ce493d6ca603

  mkdir -p "$install_dir"
  download=$(mktemp "$install_dir/.nix.XXXXXXXX")
  trap 'if [[ -e "$download" ]]; then unlink "$download"; fi' EXIT

  curl --fail --location --remove-on-error --output "$download" "$url"
  printf '%s  %s\n' "$sha256" "$download" | sha256sum --check --status
  chmod +x "$download"
  "$download" --version
  mv -fT -- "$download" "$nix_bin"
fi

cd -- "$repo_dir"
store_url="local?store=$data_dir/store&state=$data_dir/state&log=$data_dir/log"

for legacy_command in nix-env nix-store; do
  if [[ ! -e "$install_dir/$legacy_command" ]]; then
    ln -sfnT nix "$install_dir/$legacy_command"
  fi
done

export PATH="$install_dir:$PATH"
export NIX_CONFIG="${NIX_CONFIG:+$NIX_CONFIG$'\n'}store = $store_url
sandbox = false
extra-experimental-features = nix-command flakes"

exec "$nix_bin" run --inputs-from . home-manager -- switch --flake .#ubuntu
