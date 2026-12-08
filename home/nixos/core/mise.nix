{...}: {
  # Per-project tool versions (mise.toml / .tool-versions), activated in zsh.
  # Runtimes it downloads are generic Linux binaries; programs.nix-ld (system) lets them run.
  programs.mise = {
    enable = true;
    enableZshIntegration = true;
    # mise defaults to compiling runtimes from source on NixOS; nix-ld runs the prebuilt ones.
    globalConfig.settings.all_compile = false;
  };
}
