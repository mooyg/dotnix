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
}
