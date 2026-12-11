{ pkgs, ... }:
{
  home.packages = with pkgs; [
    just
    openssl
    wget
  ];

  imports = [
    ../../../base/colorscheme
    ../../c
    ../../coding-agent
    ../../container
    ../../direnv
    ../../git
    ../../haskell
    ../../latex
    ../../neovim
    ../../node
    ../../python
    ../../starship
    ../../yazi
    ../../zellij
    ../../zsh
    ../../zoxide
  ];
}
