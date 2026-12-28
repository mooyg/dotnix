# keep idklaptop reachable as a self-sufficient remote server (T3 Code, Tern, SSH over Tailscale)
{
  lib,
  pkgs,
  ...
}: let
  myvars = import ../../vars {inherit lib;};

  acPowerGuard = pkgs.writeShellApplication {
    name = "ac-power-guard";
    runtimeInputs = with pkgs; [coreutils gnugrep power-profiles-daemon systemd util-linux];
    text = ''
      set -euo pipefail

      state_dir="/run/ac-power-guard"
      mkdir -p "$state_dir"
      exec 9>"$state_dir/lock"
      flock -n 9 || exit 0

      # Wait briefly after waking from our own RTC sleep so the ACPI EC refreshes ADP0/online.
      if [ -f "$state_dir/rtc-sleep" ]; then
        sleep 3
      fi

      ac_online="$(cat /sys/class/power_supply/ADP0/online 2>/dev/null || echo 1)"
      bat_cap="$(cat /sys/class/power_supply/BAT0/capacity 2>/dev/null || echo 100)"
      bat_status="$(cat /sys/class/power_supply/BAT0/status 2>/dev/null || echo Unknown)"
      lid_state="open"
      if grep -q "closed" /proc/acpi/button/lid/*/state 2>/dev/null; then
        lid_state="closed"
      fi

      # Clear any RTC wakealarm we previously armed once awake.
      if [ -f "$state_dir/rtc-sleep" ] && [ -w /sys/class/rtc/rtc0/wakealarm ]; then
        echo 0 > /sys/class/rtc/rtc0/wakealarm || true
      fi

      # On AC power: stay awake and restore the previous power profile.
      if [ "$ac_online" = "1" ]; then
        rm -f "$state_dir/rtc-sleep"
        if [ -f "$state_dir/prev-profile" ]; then
          prev="$(cat "$state_dir/prev-profile" || true)"
          rm -f "$state_dir/prev-profile"
          if [ -n "$prev" ]; then
            powerprofilesctl set "$prev" || true
          fi
        fi
        exit 0
      fi

      # On battery (power cut): drop to power-saver to maximize outage runtime.
      cur_profile="$(powerprofilesctl get 2>/dev/null || true)"
      if [ -n "$cur_profile" ] && [ "$cur_profile" != "power-saver" ]; then
        if [ ! -f "$state_dir/prev-profile" ]; then
          printf '%s\n' "$cur_profile" > "$state_dir/prev-profile"
        fi
        powerprofilesctl set power-saver || true
      fi

      if [ "$bat_status" != "Discharging" ]; then
        exit 0
      fi

      # Keep a 20% reserve when unattended (lid closed) so S3 + RTC polling can
      # bridge ~15-20h of power outage; use 15% when lid is open.
      threshold=15
      if [ "$lid_state" = "closed" ]; then
        threshold=20
      fi

      # At <=6%, stop cycling S3 so UPower can shut down cleanly at 5%.
      if [ "$bat_cap" -le 6 ]; then
        rm -f "$state_dir/rtc-sleep"
        exit 0
      fi

      if [ "$bat_cap" -gt "$threshold" ]; then
        rm -f "$state_dir/rtc-sleep"
        exit 0
      fi

      # If a human opened the lid ahead of our scheduled RTC wake, stay awake.
      if [ -f "$state_dir/rtc-sleep" ] && [ "$lid_state" = "open" ]; then
        target="$(cat "$state_dir/rtc-sleep" 2>/dev/null || echo 0)"
        now="$(date +%s)"
        if [ $((target - now)) -gt 60 ]; then
          rm -f "$state_dir/rtc-sleep"
          exit 0
        fi
      fi

      # Poll for AC return every 15m above 10%, every 30m at 7-10%.
      interval=900
      if [ "$bat_cap" -le 10 ]; then
        interval=1800
      fi

      now="$(date +%s)"
      wake_at=$((now + interval))
      printf '%s\n' "$wake_at" > "$state_dir/rtc-sleep"
      echo 0 > /sys/class/rtc/rtc0/wakealarm
      echo "$wake_at" > /sys/class/rtc/rtc0/wakealarm

      logger -t ac-power-guard "AC offline, battery=''${bat_cap}% (lid=''${lid_state}); suspending for ''${interval}s until AC returns"
      systemctl --no-block suspend
    '';
  };
in {
  # Start user services (t3code, tern-remote, firecrawl-local) at boot without GUI login.
  users.users."${myvars.username}".linger = true;

  # Never suspend on lid close or idle (AC or battery); ride out power cuts on battery.
  services.logind.settings.Login = {
    HandleLidSwitch = "ignore";
    HandleLidSwitchExternalPower = "ignore";
    HandleLidSwitchDocked = "ignore";
    IdleAction = "ignore";
  };

  # Prevent GDM from auto-suspending the machine if it reboots unattended to the login screen.
  services.displayManager.gdm.autoSuspend = false;

  # Clean shutdown at 5% battery if a multi-day outage exhausts the S3 reserve
  # (default HybridSleep fails without hibernate swap configured).
  services.upower = {
    usePercentageForPolicy = true;
    percentageLow = 20;
    percentageCritical = 8;
    percentageAction = 5;
    criticalPowerAction = "PowerOff";
  };

  # Keep Wi-Fi responsive for remote access; auto-reboot if the kernel ever panics.
  networking.networkmanager.wifi.powersave = false;
  boot.kernelParams = ["panic=10"];

  # Emergency SSH fallback reachable strictly over Tailscale, key-only.
  services.openssh = {
    enable = true;
    openFirewall = false;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };
  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [22];

  # Outage survival guard: power-saver on AC loss, S3 + RTC wake polling below reserve.
  systemd.services.ac-power-guard = {
    description = "Manage power profile and RTC-backed S3 reserve during AC outages";
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${acPowerGuard}/bin/ac-power-guard";
    };
  };

  systemd.timers.ac-power-guard = {
    description = "Periodic AC/battery outage guard check";
    wantedBy = ["timers.target"];
    timerConfig = {
      OnBootSec = "1min";
      OnUnitActiveSec = "1min";
      AccuracySec = "10s";
    };
  };

  # Re-check AC status 3s after waking from S3 (gives ACPI EC time to refresh ADP0/online).
  systemd.services.ac-power-guard-resume = {
    description = "Check AC power after resume from suspend";
    after = ["suspend.target"];
    wantedBy = ["suspend.target"];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.systemd}/bin/systemd-run --no-block --collect --on-active=3s ${pkgs.systemd}/bin/systemctl start --no-block ac-power-guard.service";
    };
  };

  services.udev.extraRules = ''
    ACTION=="change", SUBSYSTEM=="power_supply", KERNEL=="ADP*", RUN+="${pkgs.systemd}/bin/systemctl start --no-block ac-power-guard.service"
  '';
}
