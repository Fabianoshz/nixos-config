{ pkgs, lib, inputs, config, ... }:
{
  home.stateVersion = "26.05";

  imports = [
    ./syncthing.nix
    ./firefox.nix
    ./retroarch.nix
    ./pico8.nix

    ../../../optional/kde/default.nix
    # ../../../optional/zsh/default.nix
    ../../../optional/neovim/default.nix
    ../../../optional/flatpak/default.nix

    inputs.xdg-autostart.homeManagerModules.xdg-autostart
  ];

  programs.home-manager.enable = true;

  services.mpris-proxy.enable = true;

  services.home-manager.autoExpire = {
    enable = true;
    timestamp = "-30 days";
    frequency = "weekly";
  };

  programs.plasma = {
    configFile = {
      "kwinrc"."Xwayland"."Scale" = 1.75;
    };
  };

  home.username = "fabiano";
  home.homeDirectory = "/home/fabiano";
  home.sessionVariables = {
    SYSTEMD_EDITOR = "nvim";
    EDITOR = "nvim";
    GTK_IM_MODULE = "cedilla";
    QT_IM_MODULE = "cedilla";
  };

  home.file = {
    # Enable CEF for decky-loader
    "${config.home.homeDirectory}/.local/share/Steam/.cef-enable-remote-debugging" = {
      text = "";
      executable = false;
    };
  };

  home.packages = [
    pkgs.dig
    pkgs.feishin
    pkgs.git
    pkgs.go-task
    (pkgs.jellyfin-desktop.overrideAttrs (old: {
      qtWrapperArgs = old.qtWrapperArgs ++ [ "--set MESA_LOADER_DRIVER_OVERRIDE zink" ];
    }))
    pkgs.moonlight-qt
    pkgs.unzip
    pkgs.usbutils
    pkgs.vlc

    # KDE
    pkgs.kdePackages.elisa
    pkgs.kdePackages.filelight
    pkgs.kdePackages.konsole
    pkgs.kdePackages.krdc
    pkgs.kdePackages.krfb
    pkgs.kdePackages.yakuake

    (pkgs.callPackage ../../../../pkgs/dw3-definitive { })
    (pkgs.callPackage ../../../../pkgs/gen1recomp { })
    (pkgs.unstable.starship-sf64.overrideAttrs (old: {
      postPatch = (old.postPatch or "") + ''
        substituteInPlace CMakeLists.txt \
          --replace-fail 'set(CPU_OPTION -mfpu=neon)' 'set(CPU_OPTION "")' \
          --replace-fail 'file(DOWNLOAD "https://raw.githubusercontent.com/DLTcollab/sse2neon/refs/heads/master/sse2neon.h" "''${SSE2NEON_DIR}/sse2neon.h")' \
                         'file(COPY "${pkgs.unstable.sse2neon}/include/sse2neon.h" DESTINATION "''${SSE2NEON_DIR}")'
        substituteInPlace src/audio/mixer.c \
          --replace-fail '#if defined(__SSE2__) || defined(__aarch64__)' '#if defined(__SSE2__)'
      '';
      meta = old.meta // { platforms = old.meta.platforms ++ [ "aarch64-linux" ]; };
    }))

    ((pkgs.unstable.amethyst-mod-manager.override {
      me3 = pkgs.emptyDirectory;
      umu-launcher = pkgs.emptyDirectory;
    }).overrideAttrs (old: {
      amethyst_filegraph = old.amethyst_filegraph.overrideAttrs (o: {
        nativeBuildInputs = (o.nativeBuildInputs or [ ]) ++ [ pkgs.unstable.pkg-config ];
        buildInputs = (o.buildInputs or [ ]) ++ [ pkgs.unstable.sqlite ];
      });
    }))

    (pkgs.unstable.grayjay.overrideAttrs (old: {
      makeWrapperArgs = old.makeWrapperArgs ++ [ "--set" "MESA_LOADER_DRIVER_OVERRIDE" "zink" ];
      preBuild = old.preBuild + ''
        mkdir -p JustCef/obj/justcef/net8.0/1/linux-arm64
        cp ${pkgs.fetchurl {
          url = "https://static.grayjay.app/justcef/1/JustCefNative-linux-arm64.zip";
          hash = "sha256-YmAvNmBLF2HaILdQeFC6PXei45rQscNjvmJa6R2Jlus=";
        }} JustCef/obj/justcef/net8.0/1/linux-arm64/JustCefNative-linux-arm64.zip
      '';
    }))

  ];
}
