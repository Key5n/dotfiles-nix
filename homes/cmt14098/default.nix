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
    ../../modules/hm/pack/tui
  ];

  home.packages = [
    pkgs.hello
    pkgs.just
    pkgs.curl
    pkgs.unzip
    (lib.hiPrio pkgs.python313)
    pkgs.python313Packages.kaggle
    pkgs.gcx
    pkgs.pkg-config
    pkgs.cairo
    pkgs.ffmpeg
    pkgs.fontconfig
    pkgs.corefonts
  ];

  fonts.fontconfig.enable = true;

  home.file.".terminfo".source = "${pkgs.kitty.terminfo}/share/terminfo";

  home.backupFileExtension = "backup";

  home.sessionPath = [ "${config.home.homeDirectory}/.nix-profile/bin" ];

  home.sessionVariables.LD_LIBRARY_PATH = lib.makeLibraryPath [
    pkgs.stdenv.cc.cc.lib
    pkgs.zlib
    pkgs.openssl
    pkgs.libffi
  ];

  home.sessionVariables.PKG_CONFIG_PATH = lib.makeSearchPath "lib/pkgconfig" [
    pkgs.cairo.dev
    pkgs.fontconfig.dev
  ];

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
