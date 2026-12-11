# Home Manager on Ubuntu 24.04

Build on `nixos-lab` and import the generation on Ubuntu as `cmt14098`.
Both machines must be x86-64 Linux. The Ubuntu account must have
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
  ln -sfn nix "$nix_bin_dir/nix-build"
  ln -sfn nix "$nix_bin_dir/nix-env"
  ln -sfn nix "$nix_bin_dir/nix-store"
)
```

## 2. Build, push, and activate from nixos-lab

Apply the lab account configuration with `just lab` as the lab administrator.
On `nixos-lab`, add this entry to `~/.ssh/config` for your build account, such as `key5n`.
Replace `192.0.2.10` with the Ubuntu machine's IP address or DNS name.

```sshconfig
Host ubuntu-host
  HostName 192.0.2.10
  User cmt14098
```

Check the alias with `ssh ubuntu-host`. Then run this from the checkout on
`nixos-lab` as your build account.

```sh
just ubuntu
```

The recipe writes the local build to `~/nix-custom/store` with
`/home/cmt14098/nix-custom/store` as the store path embedded in the packages.
It transfers the generation's closure over SSH and imports
and activates it on Ubuntu using the user-owned store. Use
`just ubuntu another-alias` to select a different SSH destination. Only import
a cache you built and transferred yourself because this import skips Nix
signature checks.

For updates, repeat step 2. Apply the lab system configuration again only
when its system or integrated home configuration changes.
