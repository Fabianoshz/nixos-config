{ config, pkgs, lib, ... }:

let
  retroarchWithCores = import ../../../home-manager/users/fabiano/GipsyAvenger/retroarch.nix { inherit pkgs; };
  romm-tender = pkgs.callPackage ../../../pkgs/romm-tender { retroarch = retroarchWithCores; };
  decky-pip = pkgs.callPackage ../../../pkgs/decky-pip { };
in
{
  jovian = {
    hardware.has.amd.gpu = true;
    devices.steamdeck.enable = false;
    hardware.amd.gpu.enableUserspacePerfControl = true;

    steam = {
      autoStart = true;
      desktopSession = "plasma";
      enable = true;
      updater.splash = "vendor";
      user = "fabiano";
    };

    steamos = {
      enableProductSerialAccess = false;
      enableSysctlConfig = true;
      useSteamOSConfig = false;
    };

    decky-loader = {
      enable = true;
      user = "fabiano";

      extraPackages = [
        pkgs.curl
        pkgs.ffmpeg # For GameThemeMusic plugin
        pkgs.p7zip # For framegen plugin
        pkgs.python3
      ];
      extraPythonPackages = pythonPackages: [
        pythonPackages.hid
      ];

      # Got from: https://plugins.deckbrew.xyz/plugins
      plugins = {
        "decky-framegen" = {
          src = pkgs.fetchzip {
            url = "https://cdn.tzatzikiweeb.moe/file/steam-deck-homebrew/versions/14015d5a652c78b2041fd9668685573840530c306e414aabc0d3cebf95be0642.zip";
            sha256 = "sha256-zLdX7hQRtGELrRh+hj0JA19FZyMak5Ad8HE5f3Dti/s=";
            extension = "zip";
            stripRoot = true;
          };
        };
        "decky-pip" = {
          src = decky-pip;
        };
        "hltb-for-deck" = {
          src = pkgs.fetchzip {
            url = "https://cdn.tzatzikiweeb.moe/file/steam-deck-homebrew/versions/bd54a23b0b8ec0798aa590e5be236522a593529d7680e77fb888e2971bf3d558.zip";
            sha256 = "sha256-UcfqvANnntkZ1aQQ2xx/KZp+XHCQ89yYHB/cai0hay0=";
            extension = "zip";
            stripRoot = true;
          };
        };
        "protondb-decky" = {
          src = pkgs.fetchzip {
            url = "https://cdn.tzatzikiweeb.moe/file/steam-deck-homebrew/versions/90a3453ac02709cad64096e7539fd8141fa56f99ae3441fc24a4990dc9684358.zip";
            sha256 = "sha256-+eNQRS2bW5dseLKsbP+pwZC/9QhaCjQDKLz9CWjzh+U=";
            extension = "zip";
            stripRoot = true;
          };
        };
        "SDH-CssLoader" = {
          src = pkgs.fetchzip {
            url = "https://cdn.tzatzikiweeb.moe/file/steam-deck-homebrew/versions/99beaf1374af82408e6d056e0b0147e5fca544e1035fa7ab88419231697bc231.zip";
            sha256 = "sha256-u/mVSepDeydS3j0GZ1H+r4kyQMwIRuPKaRy7eaerIKg=";
            extension = "zip";
            stripRoot = true;
          };
        };
        "SteamGridDB" = {
          src = pkgs.fetchzip {
            url = "https://cdn.tzatzikiweeb.moe/file/steam-deck-homebrew/versions/e84f5b1f111af8862b06218479491fbf61036e1bfd9f16f93f9901e9b9ebc5e0.zip";
            sha256 = "sha256-J/2vQhCAeBpWakz3jI3uihkrGNFCozYOLejTP4HVInU=";
            extension = "zip";
            stripRoot = true;
          };
        };
        "tab-master" = {
          src = pkgs.fetchzip {
            url = "https://github.com/Tormak9970/TabMaster/releases/download/v3.1.1/TabMaster_v3.1.1.zip";
            sha256 = "sha256-EXq/nKsDy/F/emlzZXVVZTchtkhXKeYMarEmd42vhUQ=";
            extension = "zip";
            stripRoot = true;
          };
        };
        "Tender" = {
          src = romm-tender;
        };
        "SDH-GameThemeMusic" = {
          src = pkgs.runCommand "SDH-GameThemeMusic-1.8.2-1"
            {
              src = pkgs.fetchzip {
                url = "https://github.com/MegalonVII/SDH-GameThemeMusic/releases/download/1.8.2-1/SDH-GameThemeMusic.zip";
                sha256 = "sha256-JnbsJVeX9HrqoUsYxx2GF1ujBeBtn42iJzOanFMTmzM=";
                stripRoot = true;
              };
            } ''
            cp -r $src $out
            chmod -R u+w $out
            substituteInPlace $out/main.py \
              --replace-fail 'os.path.join(decky.DECKY_PLUGIN_DIR, "bin", binary)' '"${lib.getExe pkgs.yt-dlp}"' \
              --replace-fail 'f"{decky.DECKY_PLUGIN_DIR}/bin/yt-dlp",' '"${lib.getExe pkgs.yt-dlp}",' \
              --replace-fail 'os.chmod(ytdlp_path, 0o755)' 'pass'
          '';
        };
      };
    };
  };

  systemd.services.decky-loader.restartTriggers =
    lib.mapAttrsToList (_: plugin: plugin.src) config.jovian.decky-loader.plugins;
}
