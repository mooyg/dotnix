{...}: {
  programs.git.enable = true;
  programs.git.settings.user.email = "mooybot@gmail.com";
  programs.git.settings.user.name = "mooyg";
  programs.git.ignores = [
    "target"
    ".vscode"
    ".direnv"
    "*~"
    "*.swp"
    "node_modules"
  ];

  # Install gh and register it as git's credential helper for github.com,
  # so HTTPS clones/pushes reuse the `gh auth login` token.
  programs.gh.enable = true;
  programs.gh.gitCredentialHelper.enable = true;
}
