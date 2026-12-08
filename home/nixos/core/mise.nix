{...}: {
  # Per-project tool versions (mise.toml / .tool-versions), activated in zsh.
  # Runtimes it downloads are generic Linux binaries; programs.nix-ld (system) lets them run.
  programs.mise = {
    enable = true;
    enableZshIntegration = true;
  };
}
