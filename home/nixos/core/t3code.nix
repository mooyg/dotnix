{pkgs, ...}: let
  # nixpkgs' t3code lags upstream (stuck on 0.1.8) and can't be bumped by override: newer
  # releases need a newer pnpm than nixpkgs has. Use upstream's prebuilt Linux builds instead.
  # To update: change version, set both hashes to "", rebuild and copy each hash from the errors.
  version = "0.1.15";
  release = "https://github.com/pingdotgg/t3code/releases/download/v${version}";

  # Upstream has no setting to turn telemetry off; opt out like nixpkgs does.
  # https://github.com/pingdotgg/t3code/issues/1397
  profile = ''export T3CODE_TELEMETRY_ENABLED="''${T3CODE_TELEMETRY_ENABLED:-false}"'';

  # Desktop app (`t3code-desktop`).
  appimage = pkgs.fetchurl {
    url = "${release}/T3-Code-x86_64.AppImage";
    hash = "sha256-rgdPSRFqAxLxQnS77RQONukf0ftNP/aHlZcP6cJzM6k=";
  };
  appimageContents = pkgs.appimageTools.extractType2 {
    pname = "t3code";
    inherit version;
    src = appimage;
  };
  desktop = pkgs.appimageTools.wrapType2 {
    pname = "t3code-desktop";
    inherit version profile;
    src = appimage;
    extraPkgs = pkgs: [pkgs.libsecret pkgs.vulkan-loader];
    extraInstallCommands = ''
      install -Dm444 ${appimageContents}/*.desktop $out/share/applications/t3code.desktop
      substituteInPlace $out/share/applications/t3code.desktop \
        --replace-quiet 'Exec=AppRun' 'Exec=t3code-desktop'
      cp -r ${appimageContents}/usr/share/icons $out/share/ 2>/dev/null || true
    '';
  };

  # CLI (`t3`): a prebuilt binary with bundled native node modules, run in an FHS env.
  cliDist = pkgs.fetchzip {
    url = "${release}/t3-${version}-linux-x64.tar.gz";
    hash = "sha256-wpVZM7MrG4KGXOkcAQQ0kAqs132VKhKH0RL5eANcn40=";
  };
  cli = pkgs.buildFHSEnv {
    name = "t3";
    inherit profile;
    targetPkgs = pkgs: [pkgs.stdenv.cc.cc.lib pkgs.libsecret pkgs.vulkan-loader];
    runScript = "${cliDist}/t3";
  };

  # Pin T3's speech worker to one thread per physical core to prevent ggml-cpu
  # spin-barrier stalls across hyperthreads, without limiting agent/build jobs.
  speechAffinityScript = pkgs.writeShellApplication {
    name = "t3-speech-affinity";
    runtimeInputs = with pkgs; [coreutils gawk inotify-tools procps util-linux];
    text = ''
      models_dir="$HOME/.t3/userdata/speech/models"
      mkdir -p "$models_dir"

      physical_cores="$(
        awk -F'[-,]' '{print $1}' /sys/devices/system/cpu/cpu[0-9]*/topology/thread_siblings_list \
          | sort -nu \
          | paste -sd,
      )"
      [ -n "$physical_cores" ] || exit 0

      pin_workers() {
        local pid
        while read -r pid; do
          [ -n "$pid" ] || continue
          taskset -apc "$physical_cores" "$pid" >/dev/null 2>&1 || true
        done < <(pgrep -f '/t3 __speech-worker' || true)
      }

      pin_workers

      inotifywait -m -q -e open --format '%f' "$models_dir" | while read -r file; do
        case "$file" in
          *.gguf) pin_workers ;;
        esac
      done
    '';
  };
in {
  home.packages = [desktop cli];

  systemd.user.services.t3-speech-affinity = {
    Unit = {
      Description = "Pin T3 Code speech worker to physical CPU cores";
      After = ["default.target"];
    };
    Service = {
      ExecStart = "${speechAffinityScript}/bin/t3-speech-affinity";
      Restart = "on-failure";
      RestartSec = 2;
    };
    Install = {
      WantedBy = ["default.target"];
    };
  };
}
