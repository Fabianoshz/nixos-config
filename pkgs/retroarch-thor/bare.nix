{ lib, retroarch-bare, fetchFromGitHub, makeBinaryWrapper }:
retroarch-bare.overrideAttrs (old: {
  version = "1.22.2-unstable-2026-12-10";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "RetroArch";
    rev = "e6d68fe5d541711eae46ff0207fce9e808e2a467";
    hash = "sha256-iD0/TzKOYJJfcxHDenQ6utpqUSEBMRAQQQFB5lLsG0I=";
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
