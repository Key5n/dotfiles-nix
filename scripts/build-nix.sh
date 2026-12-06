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

bootstrap_dir=$(mktemp -d)
trap 'rm -rf -- "$bootstrap_dir"' EXIT

curl -fsSL https://astral.sh/uv/install.sh -o "$bootstrap_dir/install-uv.sh"
UV_UNMANAGED_INSTALL="$bootstrap_dir/bin" sh "$bootstrap_dir/install-uv.sh"

export UV_PYTHON_INSTALL_DIR="$bootstrap_dir/python"
export UV_CACHE_DIR="$bootstrap_dir/cache"
uv_bin="$bootstrap_dir/bin/uv"
tools_dir="$bootstrap_dir/tools"
build_dir="$bootstrap_dir/build"
"$uv_bin" venv "$tools_dir"
"$uv_bin" pip install --python "$tools_dir/bin/python" meson ninja
export PATH="$tools_dir/bin:$PATH"

meson setup "$build_dir" "$source_dir" \
  -Dprefix="$install_dir" \
  -Dlibstore:store-dir="$data_dir/store" \
  -Dlocalstatedir="$data_dir/var"
meson compile -C "$build_dir"
meson install -C "$build_dir"
