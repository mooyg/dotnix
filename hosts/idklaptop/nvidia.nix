{config, ...}: {
  # Enable OpenGL
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  # Load nvidia driver for Xorg and Wayland
  services.xserver.videoDrivers = ["nvidia"];
  hardware.nvidia-container-toolkit.enable = true;

  hardware.nvidia = {
    # Modesetting is required.
    modesetting.enable = true;

    # Save and restore VRAM across suspend/resume. Without this, waking from S3
    # triggers NVRM Xid 13 / atomic modeset -11 and freezes Hyprland.
    powerManagement.enable = true;

    # Fine-grained power management. Turns off GPU when not in use.
    # Only applies to PRIME offload setups.
    powerManagement.finegrained = false;

    # Open kernel modules are recommended for Turing+ (GTX 1650) and enable
    # kernel suspend notifiers (NVreg_UseKernelSuspendNotifiers=1) on driver 595+.
    open = true;

    # Enable the Nvidia settings menu,
    # accessible via `nvidia-settings`.
    nvidiaSettings = true;

    # Optionally, you may need to select the appropriate driver version for your specific GPU.
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };
}
