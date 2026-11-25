# conky-probes.nix

# conky-probes.nix

# Background services that write the SSH and DDNS rows of the Conky panel to
# /run/conky-panel. Each probe runs only when the feature it watches is on.

{ config, lib, pkgs, ... }:
let
  ddnsHost = config.host.ddns.domain;
  stateDir = "/run/conky-panel";
  sshPort  = builtins.head config.services.openssh.ports;

  # Atomic write: readers never see a half-written file.
  emitFn = name: ''
    emit() {
      local tmp
      tmp=$(mktemp -p ${stateDir} ".${name}.XXXXXX")
      cat > "$tmp"
      chmod 0644 "$tmp"
      mv -f "$tmp" ${stateDir}/${name}
    }
  '';

  sshProbe = pkgs.writeShellApplication {
    name = "conky-probe-ssh";
    runtimeInputs = with pkgs; [ coreutils gnugrep iproute2 systemd ];
    text = emitFn "ssh" + ''
      sessions=$(ss -Htn state established "( sport = :${toString sshPort} )" | wc -l)

      failures=$(journalctl --unit sshd.service --since '24 hours ago' --output cat --no-pager \
        | grep -E 'Invalid user|Failed (password|publickey)|authenticating user .*\[preauth\]' || true)

      attempts=0
      sources=0
      if [[ -n $failures ]]; then
        attempts=$(wc -l <<< "$failures")
        sources=$({ grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}|([0-9a-f]{0,4}:){2,}[0-9a-f]{0,4}' <<< "$failures" || true; } \
          | sort -u | wc -l)
      fi

      emit <<EOF
      sessions=$sessions
      attempts=$attempts
      sources=$sources
      EOF
    '';
  };

  ddnsProbe = pkgs.writeShellApplication {
    name = "conky-probe-ddns";
    runtimeInputs = with pkgs; [ coreutils curl dnsutils gnugrep ];
    text = emitFn "ddns" + ''
      ipv4='^([0-9]{1,3}\.){3}[0-9]{1,3}$'

      public=$(curl -4 --silent --fail --max-time 5 https://api.ipify.org || true)
      [[ $public =~ $ipv4 ]] || public=""

      # Ask a public resolver directly, bypassing local caches.
      record=$(dig +short +time=3 +tries=1 A ${lib.escapeShellArg ddnsHost} @1.1.1.1 \
        | grep -E "$ipv4" | tail -n 1 || true)

      if [[ -z $public || -z $record ]]; then status=unknown
      elif [[ $public == "$record" ]];   then status=synced
      else                                    status=stale
      fi

      emit <<EOF
      ip=$public
      record=$record
      status=$status
      EOF
    '';
  };

  mkProbe = { name, script, interval, groups ? [ ] }: {
    services."conky-probe-${name}" = {
      description = "Conky panel probe (${name})";
      serviceConfig = {
        Type = "oneshot";
        ExecStart = lib.getExe script;
        User = "conky-panel";
        Group = "conky-panel";
        SupplementaryGroups = groups;
        ProtectSystem = "strict";
        ReadWritePaths = [ stateDir ];
        ProtectHome = true;
        PrivateTmp = true;
        NoNewPrivileges = true;
        RestrictAddressFamilies = [ "AF_INET" "AF_INET6" "AF_UNIX" "AF_NETLINK" ];
      };
    };
    timers."conky-probe-${name}" = {
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnBootSec = "20s";
        OnUnitActiveSec = interval;
        AccuracySec = "5s";
      };
    };
  };
in
{
  config = lib.mkIf (config.host.desktop.enable && config.host.desktop.conky.enable) {
    users.users.conky-panel = { isSystemUser = true; group = "conky-panel"; };
    users.groups.conky-panel = { };

    systemd = lib.mkMerge [
      { tmpfiles.rules = [ "d ${stateDir} 0755 conky-panel conky-panel -" ]; }
      (lib.mkIf config.host.ssh.enable (mkProbe { name = "ssh"; script = sshProbe; interval = "1min"; groups = [ "systemd-journal" ]; }))
      (lib.mkIf (ddnsHost != null) (mkProbe { name = "ddns"; script = ddnsProbe; interval = "5min"; }))
    ];
  };
}