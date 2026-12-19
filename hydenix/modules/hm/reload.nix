{ self, ... }:
{ flake.modules.homeManager.hydenix =

{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.hydenix.hm.hyde.reloadOnUpgrade;

  # Changes whenever hydenix changes: a new release, a new commit, or a local edit.
  # `self` is hydenix's own source in the store; pkgs.hyde covers the HyDE files it installs.
  version = "${self.outPath or "unknown"}:${pkgs.hyde}";

  script = pkgs.writeShellScript "hydenix-reload-on-upgrade" ''
    set -u
    state="''${XDG_STATE_HOME:-$HOME/.local/state}/hydenix"
    stamp="$state/reloaded-for"
    mkdir -p "$state"

    # Already reloaded for this version: nothing to do.
    if [ "$(cat "$stamp" 2>/dev/null || true)" = "${version}" ]; then
      exit 0
    fi

    # Wait until Hyprland answers (up to 60 s).
    for _ in $(seq 60); do
      if [ -z "''${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
        # not imported into the user manager: use the newest running instance
        sig=$(ls -t "''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/hypr" 2>/dev/null | head -n 1 || true)
        [ -n "$sig" ] && export HYPRLAND_INSTANCE_SIGNATURE="$sig"
      fi
      hyprctl monitors >/dev/null 2>&1 && break
      sleep 1
    done
    hyprctl monitors >/dev/null 2>&1 || { echo "Hyprland is not reachable, will retry next login"; exit 1; }

    if [ -f "$stamp" ]; then
      echo "hydenix upgraded, running hyde-shell reload"
    else
      echo "first hydenix start, running hyde-shell reload"
    fi

    # Record the version only after a successful reload, so a failure is retried next login.
    hyde-shell reload && printf '%s' "${version}" > "$stamp"
  '';
in
{
  options.hydenix.hm.hyde.reloadOnUpgrade = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = config.hydenix.hm.hyde.enable;
      description = ''
        Run `hyde-shell reload` once after Hyprland starts, on the first login after
        installing hydenix and on the first login after any change to hydenix.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.user.services.hydenix-reload-on-upgrade = {
      Unit = {
        Description = "Run hyde-shell reload after a hydenix install or upgrade";
        After = [ "graphical-session.target" ];
        PartOf = [ "graphical-session.target" ];
      };
      Service = {
        Type = "oneshot";
        ExecStart = "${script}";
        Environment = "PATH=${
          lib.makeBinPath (
            with pkgs;
            [
              hyprland
              coreutils
              bash
              gnused
              gawk
              util-linux
              which
              hyde
            ]
          )
        }:${config.home.homeDirectory}/.local/lib/hyde:${config.home.homeDirectory}/.local/bin";
      };
      Install.WantedBy = [ "graphical-session.target" ];
    };
  };
}
;}