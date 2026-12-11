{ lib
, stdenv
, fetchFromGitHub
, cmake
, ninja
, python3
, binutils-unwrapped
, directx-shader-compiler
, sdl3
, curl
, kdePackages
, makeWrapper
, copyDesktopItems
, makeDesktopItem
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "dw3-definitive";
  version = "0.9.5";

  src = fetchFromGitHub {
    owner = "al4xdev";
    repo = "digimon-world-3-definitive-edition";
    tag = "v${finalAttrs.version}";
    fetchSubmodules = true;
    hash = "sha256-yCeeoRPnGiJDmNpxNs4psliWZGWkUSks0eJ0S0/vxtM=";
  };

  nativeBuildInputs = [
    cmake
    ninja
    (python3.withPackages (ps: [ ps.jsonschema ]))
    binutils-unwrapped
    directx-shader-compiler
    makeWrapper
    copyDesktopItems
  ];

  buildInputs = [ sdl3 ];

  hardeningDisable = [ "fortify" ];

  env = {
    PSXSTACK_VERSION = finalAttrs.version;
    DW3_VERSION = finalAttrs.version;
  };

  dontUseCmakeConfigure = true;

  buildPhase = ''
    runHook preBuild
    cmake -S port -B build/port -G Ninja -DCMAKE_BUILD_TYPE=Release \
      -DPSXSTACK_SDL=ON -DPSXSTACK_DXC=${lib.getExe' directx-shader-compiler "dxc"}
    cmake --build build/port -j $NIX_BUILD_CORES
    cmake -S launcher -B build/launcher -G Ninja -DCMAKE_BUILD_TYPE=Release
    cmake --build build/launcher -j $NIX_BUILD_CORES --target dw2003-launcher
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 -t $out/bin build/port/dw2003 build/launcher/dw2003-launcher
    cp -r build/port/mods $out/bin/mods
    install -Dm644 .ci-cd/linux/appimage/dw2003recomp.svg \
      $out/share/icons/hicolor/scalable/apps/dw2003recomp.svg
    install -Dm644 -t $out/share/licenses/dw3-definitive LICENSE
    install -Dm644 launcher/LICENSES/*.txt -t $out/share/licenses/dw3-definitive
    wrapProgram $out/bin/dw2003-launcher \
      --prefix PATH : ${lib.makeBinPath [ python3 curl kdePackages.kdialog ]}
    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "dw3-definitive";
      desktopName = "Digimon World 3: Definitive Edition";
      exec = "dw2003-launcher";
      icon = "dw2003recomp";
      categories = [ "Game" ];
    })
  ];

  meta = {
    description = "Native PC remaster of Digimon World 3 (PS1) from its decompilation; needs your own EU disc";
    homepage = "https://dw3-definitive.pages.dev/";
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" "aarch64-linux" ];
    mainProgram = "dw2003-launcher";
  };
})
