#!/usr/bin/env bash
set -eu

if [[ $(uname -s) != Linux ]]; then
  echo 'This script requires Linux.' >&2
  exit 1
fi

version=2.35.6
install_dir="$HOME/opt/nix-$version"
source_dir="$install_dir/src"
data_dir="$HOME/nix-custom"

mkdir -p "$install_dir" "$data_dir"
if [[ ! -d "$source_dir/.git" ]]; then
  git clone --depth 1 --branch "$version" https://github.com/NixOS/nix.git "$source_dir"
fi

cd "$source_dir"
meson setup build \
  -Dprefix="$install_dir" \
  -Dlibstore:store-dir="$data_dir/store" \
  -Dlocalstatedir="$data_dir/var"
meson compile -C build
meson install -C build
