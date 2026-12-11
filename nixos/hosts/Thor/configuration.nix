{ config, pkgs, lib, inputs, ... }:

let
  general = builtins.fromJSON (builtins.readFile ../../../sensitive/general.json);
in
{
  imports = [
    ./decky-loader.nix
    ./inputplumber
    ./steam-storage.nix
    ./sunshine.nix
  ];

  thor.user = "fabiano";
  thor.storage = "internal";

  home-manager.startAsUserService = true;

  users.users.fabiano = {
    isNormalUser = true;
    openssh.authorizedKeys.keys = [ general.ssh.general ];
  };

  systemd.services."drkonqi-coredump-processor@".enable = false;
  systemd.user.sockets.drkonqi-coredump-launcher.enable = false;

  services.orca.enable = false;
  services.speechd.enable = false;

  networking = {
    hostName = lib.mkForce "Thor";

    firewall = {
      enable = true;
      allowedTCPPortRanges = [
        { from = 3389; to = 3389; } # RDP
        { from = 8384; to = 8384; } # Syncthing web
        { from = 22000; to = 22000; } # Syncthing
      ];
      allowedUDPPortRanges = [
        { from = 21027; to = 21027; } # Syncthing
        { from = 22000; to = 22000; } # Syncthing
      ];
    };
  };

  programs.kdeconnect.enable = true;

  nix = {
    settings.experimental-features = [ "nix-command" "flakes" ];
    optimise.automatic = true;
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 30d";
    };
  };

  nixpkgs.config.allowUnfreePredicate = pkg:
    builtins.elem (lib.getName pkg) [
      "starship-sf64"
      "grayjay"
      "grayjay-frontend"
      "grayjay-libcurlshim"
    ];

  services.openssh.enable = true;
  time.timeZone = lib.mkForce "America/Sao_Paulo";
  # Steam's sandbox hides the zone name behind /.host-etc/localtime (UI shows Etc/Unknown).
  environment.sessionVariables.TZ = config.time.timeZone;
  i18n.defaultLocale = lib.mkForce "en_US.UTF-8";


  systemd.user.services.thor-gamescope.environment.GAMESCOPE_BOTTOM_SCREEN_TITLES =
    "^RetroArch - Screen [2-9]$";

  services.udev.extraHwdb = ''
    evdev:input:b0003v2020p3001*
     EVDEV_ABS_02=240:1552
     EVDEV_ABS_05=240:1552
  '';

  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 50;
  };
  boot.kernel.sysctl."vm.swappiness" = 180;

  boot.consoleLogLevel = 0;
  boot.kernelParams = [
    "quiet"
    "rd.systemd.show_status=false"
    "systemd.show_status=false"
    "fbcon=rotate:1"
    "rd.udev.log_level=3"
    "udev.log_priority=3"
    "vt.global_cursor_default=0"
  ];

  environment.systemPackages = with pkgs; [
    vim
    htop
    gamescope

    (callPackage ../../../pkgs/RetroLauncher { })
  ];

  nixpkgs.overlays = [
    (final: prev: {
      libretro = prev.libretro // {
        ppsspp = prev.libretro.ppsspp.overrideAttrs (old: {
          meta = old.meta // {
            broken = false;
            badPlatforms = [ ];
          };
        });
      };
    })
  ];

  system.stateVersion = lib.mkForce "26.05";
}
