{
  config,
  lib,
  pkgs,
  ...
}:
{
  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home.username = "cmt14098";
  home.homeDirectory = "/home/cmt14098";

  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "26.11"; # Please read the comment before changing.

  imports = [
    ../../modules/hm/git
    ../../modules/hm/zsh
    ../../modules/hm/starship
    ../../modules/hm/coding-agent
    ../../modules/hm/zoxide
    ../../modules/hm/python
    ../../modules/hm/latex
    ../../modules/hm/zellij
    ../../modules/hm/neovim
  ];

  home.packages = [
    pkgs.hello
    pkgs.just
  ];

  home.backupFileExtension = "backup";

  home.sessionPath = [ "${config.home.homeDirectory}/.nix-profile/bin" ];

  home.file.".profile" = {
    force = true;
    text = ''
      . "${config.home.sessionVariablesPackage}/etc/profile.d/hm-session-vars.sh"

      if [ -x "$HOME/opt/nix-2.35.6/nix" ]; then
        export PATH="$HOME/opt/nix-2.35.6:$PATH"
      fi

      case $- in
        *i*)
          if [ -n "''${BASH_VERSION-}" ] && shopt -q login_shell && [ -z "''${BASH_EXECUTION_STRING-}" ]; then
            exec ${lib.getExe config.programs.zsh.package} -l
          fi
          ;;
      esac
    '';
  };

  programs.starship.settings = builtins.fromTOML (builtins.readFile ./starship.toml);
  programs.zellij.settings.default_shell = lib.getExe config.programs.zsh.package;
}
