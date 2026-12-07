{ lib, retroarch-bare, fetchFromGitHub, makeBinaryWrapper }:
retroarch-bare.overrideAttrs (old: {
  version = "1.22.2-unstable-2026-12-01";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "RetroArch";
    rev = "35eefa81280b6dee480a7e86d7572d4dd4baee99";
    hash = "sha256-mIkauhDu+RKt50XWx9V7f4swdXSeL+vsYDqtQiadHbE=";
  };

  nativeBuildInputs = old.nativeBuildInputs ++ [ makeBinaryWrapper ];

  # Vulkan would pick vk_wayland under gamescope; the screen windows and
  # gamescope's bottom-screen title rule are X11 only.
  postInstall = old.postInstall + ''
    wrapProgram $out/bin/retroarch --unset WAYLAND_DISPLAY
  '';

  configureFlags =
    lib.filter
      (
        f: !lib.elem f [
          "--disable-builtinmbedtls"
          "--enable-systemmbedtls"
          "--disable-builtinzlib"
        ]
      )
      old.configureFlags
    ++ [
      "--enable-mbedtls"
      "--enable-zlib"
      "--enable-video_windows"
    ];
})
