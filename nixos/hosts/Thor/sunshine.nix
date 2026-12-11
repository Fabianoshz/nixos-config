{ pkgs, config, lib, steam-launcher, ... }:
let
  sunshine-steam-sync = pkgs.callPackage ../../../pkgs/sunshine-steam-sync { };

  steam = pkgs.writeShellScriptBin "steam" ''
    exec ${steam-launcher} "$@"
  '';

  appsFormat = pkgs.formats.json { };
  staticAppsFile = appsFormat.generate "apps.json" config.services.sunshine.applications;

  general = builtins.fromJSON (builtins.readFile ../../../sensitive/general.json);
  steamgriddb = builtins.fromJSON (builtins.readFile ../../../sensitive/steamgriddb.json);
in
{
  services = {
    sunshine = {
      enable = true;
      autoStart = true;
      capSysAdmin = true;
      openFirewall = true;
      settings = {
        back_button_timeout = 2000;
        encoder = "software";
        file_apps = lib.mkForce "/home/fabiano/.config/sunshine/apps.json";
        csrf_allowed_origins = "https://thor.pvt.${general.domain}:47990";
      };
      applications = {
        env = {
          PATH = "$(PATH):$(HOME)/.local/bin:${sunshine-steam-sync}/bin";
        };
        apps = [
          {
            name = "Desktop";
          }
        ];
      };
    };
  };

  systemd.user.services.sunshine-steam-sync = {
    description = "Sync Steam games to Sunshine apps configuration";

    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${sunshine-steam-sync}/bin/sunshine-steam-sync";
    };

    environment = {
      SUNSHINE_STATIC_APPS = "${staticAppsFile}";
      SUNSHINE_APPS_OUTPUT = "/home/fabiano/.config/sunshine/apps.json";
      STEAMGRIDDB_API_KEY = steamgriddb.api_key;
    };
  };

  systemd.user.timers.sunshine-steam-sync = {
    description = "Periodically sync Steam games to Sunshine";
    wantedBy = [ "timers.target" ];

    timerConfig = {
      OnBootSec = "1min";
      OnUnitActiveSec = "1h";
      Unit = "sunshine-steam-sync.service";
    };
  };

  systemd.user.services.sunshine-game-launcher = {
    description = "Sunshine game launcher daemon";
    wantedBy = [ "default.target" ];

    serviceConfig = {
      Type = "simple";
      ExecStart = "${sunshine-steam-sync}/bin/sunshine-game-launcher";
      Restart = "on-failure";
      RestartSec = "5s";
    };

    environment = {
      PATH = lib.mkForce "${steam}/bin:/run/current-system/sw/bin:/home/fabiano/.local/bin";
    };
  };
}
