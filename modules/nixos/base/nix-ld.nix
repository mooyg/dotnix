{pkgs, ...}: {
  # Run unpatched, dynamically linked Linux binaries (e.g. mise runtimes, T3 Code's headless Chrome).
  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    # Shared libraries required by T3 Code's bundled chrome-headless-shell (html_preview / preview_*)
    alsa-lib
    at-spi2-atk
    at-spi2-core
    cairo
    cups
    dbus
    expat
    glib
    libdrm
    libgbm
    libx11
    libxcb
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxkbcommon
    libxrandr
    mesa
    nspr
    nss
    pango
    # Vulkan loader for T3 Code's local speech worker (@transcribe-cpp Vulkan GPU backend)
    vulkan-loader
  ];
}
