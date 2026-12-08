# Home Manager on Ubuntu 24.04

Build on `nixos-lab` and import the generation on Ubuntu as `cmt14098`.
Both machines must be x86-64 Linux and the account must have
`/home/cmt14098` as its home directory. The absolute store path
`/home/cmt14098/nix-custom/store` is embedded in the built programs, which
run directly on Ubuntu without sudo, user namespaces, or PRoot. The first lab
build compiles dependencies for this store because the public NixOS cache
uses `/nix/store`.

## 1. Install static Nix on Ubuntu

Log in as `cmt14098`. Run this once to install the checksum-pinned static
binary and the command names Home Manager uses during activation.

```sh
(
  set -eu
  nix_bin_dir="$HOME/opt/nix-2.35.6"
  mkdir -p "$nix_bin_dir"
  download=$(mktemp "$nix_bin_dir/.nix.XXXXXXXX")
  trap 'if [ -e "$download" ]; then unlink "$download"; fi' EXIT

  curl --fail --location --output "$download" \
    'https://hydra.nixos.org/build/355963781/download/2/nix-static-x86_64-unknown-linux-musl-2.35.6/bin/nix'
  printf '%s  %s\n' \
    81b932c7dff249f6d1a821e734005e4ae96ca5c559ab353eaba2ce493d6ca603 \
    "$download" | sha256sum --check
  chmod +x "$download"
  mv "$download" "$nix_bin_dir/nix"
  ln -sfn nix "$nix_bin_dir/nix-env"
  ln -sfn nix "$nix_bin_dir/nix-store"
)
```

## 2. Build, push, and activate from nixos-lab

Apply the lab account configuration with `just lab` as the lab administrator.
Then run this from a checkout on `nixos-lab` as `cmt14098`. Replace
`ubuntu-host` with the Ubuntu machine's SSH hostname. The lab pushes the
closure as a file cache over SSH, then imports and activates it on Ubuntu
using the user-owned store. Only import a cache you built and transferred
yourself because this import skips Nix signature checks.

```sh
(
  set -eu
  ubuntu_host=cmt14098@ubuntu-host
  data_dir="$HOME/nix-custom"
  store_dir="$data_dir/store"
  mkdir -p "$data_dir"

  export NIX_CONFIG="store = local?store=$store_dir&state=$data_dir/state&log=$data_dir/log
sandbox = true
sandbox-fallback = false
experimental-features = nix-command flakes"

  generation=$(nix build --out-link "$data_dir/ubuntu-generation" \
    --print-out-paths .#homeConfigurations.cmt14098.activationPackage)
  cache_dir=$(mktemp -d "$data_dir/ubuntu-cache.XXXXXXXX")
  nix copy --to "file://$cache_dir?store=$store_dir" "$generation"

  ssh "$ubuntu_host" 'mkdir -p "$HOME/nix-custom"'
  scp -r "$cache_dir" "$ubuntu_host:$data_dir/"
  ssh "$ubuntu_host" sh -s -- "$generation" "$cache_dir" <<'EOF'
set -eu
data_dir="$HOME/nix-custom"
export PATH="$HOME/opt/nix-2.35.6:$PATH"
export NIX_CONFIG="store = local?store=$data_dir/store&state=$data_dir/state&log=$data_dir/log
sandbox = false
experimental-features = nix-command flakes"
nix copy --from "file://$2?store=$data_dir/store" --no-check-sigs "$1"
"$1/activate"
EOF
  printf 'You can delete the temporary cache on both machines at %s\n' "$cache_dir"
)
```

Activation installs a user-level `nix.conf` that selects the custom store.
Add this line to your shell startup file to use Nix and the installed
programs interactively.

```sh
export PATH="$HOME/opt/nix-2.35.6:$HOME/.nix-profile/bin:$PATH"
```

For updates, repeat step 2. Apply the lab system configuration again only
when its system or integrated home configuration changes.
