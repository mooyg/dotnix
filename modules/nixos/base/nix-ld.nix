{...}: {
  # Run unpatched, dynamically linked Linux binaries (e.g. runtimes installed by mise).
  programs.nix-ld.enable = true;
}
