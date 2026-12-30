{
  pkgs,
  config,
  lib,
  ...
}:
let
  notifyScript = "${config.home.homeDirectory}/.codex/notify.py";
in
{
  home.packages =
    with pkgs;
    [
      codex
      agent-browser
    ]
    ++ lib.optional stdenv.hostPlatform.isLinux bubblewrap
    ++ lib.optional stdenv.hostPlatform.isDarwin terminal-notifier
    ++ lib.optional (!stdenv.hostPlatform.isDarwin) libnotify;

  # Script used by Codex event notifications (installed to ~/.codex/notify.py).
  home.file.".codex/notify.py" = {
    source = ./notify.py;
    executable = true;
  };
  home.file.".codex/codex.svg".source = ./codex.svg;
  home.file.".codex/rules/default.rules" = {
    source = ./default.rules;
    force = true;
  };

  # Remove any existing Codex config, then recreate with hook settings.
  home.activation.installCodexConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    codex_config="${config.home.homeDirectory}/.codex/config.toml"
    if [ -e "$codex_config" ]; then
      rm -f "$codex_config"
    fi
    mkdir -p "${config.home.homeDirectory}/.codex"
    cat > "$codex_config" <<'EOF'
    approval_policy = "on-request"
    approvals_reviewer = "auto_review"

    [features]
    hooks = true

    [sandbox_workspace_write]
    network_access = true

    [[hooks.PermissionRequest]]
    [[hooks.PermissionRequest.hooks]]
    type = "command"
    command = 'python3 "${notifyScript}" PermissionRequest'

    [[hooks.Stop]]
    [[hooks.Stop.hooks]]
    type = "command"
    command = 'python3 "${notifyScript}" Stop'
    EOF
  '';

  home.file.".codex/prompts".source = ./prompts;

  imports = [
    ./skills/pdf
    ./skills/gh-stack
  ];
}
