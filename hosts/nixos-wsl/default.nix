{
  nixos-wsl,
  pkgs,
  user-name,
  ...
}:
{
  imports = [
    nixos-wsl.nixosModules.default
    ../../modules/base/secrets.nix
    ../../modules/base/zsh.nix
    ../../modules/base/tailscale.nix
  ];

  networking.hostName = "nixos-wsl"; # Define your hostname.

  wsl = {
    enable = true;
    defaultUser = user-name;
    docker-desktop.enable = true;
  };

  nixpkgs.config.allowUnfree = true;

  programs.nix-ld.enable = true;

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # Need to install fira-code and configure terminal in Windows
  fonts.packages = with pkgs; [
    fira-code
  ];

  system.stateVersion = "25.05";
}
