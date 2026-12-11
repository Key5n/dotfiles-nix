{
  pkgs,
  config,
  ...
}:
let
  # the path to nvim directory
  # to make this symlink work, we need to git clone this repo to your home directory.
  configPath = "${config.home.homeDirectory}/dotfiles-nix/modules/hm/neovim/nvim";
in
{
  xdg.configFile."nvim".source = config.lib.file.mkOutOfStoreSymlink configPath;

  programs.neovim = {
    enable = true;

    defaultEditor = true;
    viAlias = true;
    vimAlias = true;

    sideloadInitLua = true;

    extraPackages = [ pkgs.stdenv.cc ];

    withRuby = false;
    withPython3 = false;
  };

  home.packages = with pkgs; [
    #-- python
    ty
    ruff

    #-- nix
    nil
    nixfmt

    #-- bash
    bash-language-server
    shellcheck
    shfmt

    #-- lua
    stylua
    lua-language-server
    luajitPackages.luarocks-nix

    #-- latex
    texlab
    (pkgs.callPackage ./libtexprintf.nix { }) # utftex for render-markdown.nvim

    #-- javascript/typescript
    typescript-language-server
    vscode-langservers-extracted
    tailwindcss-language-server

    yaml-language-server
    # prettier
    prettierd
    marksman
    glow
    dockerfile-language-server
    tree-sitter

    ripgrep
    gdu
    bottom
    fd
  ];
}
