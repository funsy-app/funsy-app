# Funsy's desktop app as its releases ship it for Linux (the
# Funsy_<version>_linux-<arch>.tar.gz download), fitted to NixOS: nothing is
# compiled. sources.json, which Funsy's Promote workflow writes, names the
# version and each system's file.
{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  copyDesktopItems,
  makeDesktopItem,
  alsa-lib,
  at-spi2-atk,
  at-spi2-core,
  cairo,
  cups,
  dbus,
  expat,
  fontconfig,
  freetype,
  glib,
  gtk3,
  libdrm,
  libgbm,
  libGL,
  libpulseaudio,
  libusb1,
  libva,
  libxkbcommon,
  ncurses,
  nspr,
  nss,
  pango,
  systemd,
  vulkan-loader,
  wayland,
  xorg,
  zlib,
  sources,
  # Another archive than the release's (a local build).
  localArchive ? null,
}:

let
  system = stdenv.hostPlatform.system;
  release =
    if sources.version == null then
      throw "funsy: no release published to this flake yet"
    else
      sources.${system} or (throw "funsy: no build for ${system}");
  # Loaded at run time rather than linked: the GPU, video decoding, sound.
  runtimeLibs = [
    libGL
    libva
    libpulseaudio
    systemd
    vulkan-loader
    wayland
  ]
  # Funsy VR's, for a headset connected to the computer.
  ++ lib.optionals stdenv.hostPlatform.isx86_64 [
    alsa-lib
    dbus
    fontconfig
    libxkbcommon
    stdenv.cc.cc.lib
    xorg.libX11
    xorg.libXcursor
    xorg.libXext
    xorg.libXi
    xorg.libXinerama
    xorg.libXrandr
    xorg.libXrender
  ];
in
stdenv.mkDerivation {
  pname = "funsy";
  version = if sources.version == null then "0" else sources.version;

  src = if localArchive != null then localArchive else fetchurl { inherit (release) url hash; };

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
    copyDesktopItems
  ];

  buildInputs = [
    alsa-lib
    at-spi2-atk
    at-spi2-core
    cairo
    cups
    dbus
    expat
    fontconfig
    freetype
    glib
    gtk3
    libdrm
    libgbm
    libusb1
    libxkbcommon
    ncurses
    nspr
    nss
    pango
    stdenv.cc.cc.lib
    systemd
    xorg.libX11
    xorg.libXcomposite
    xorg.libXdamage
    xorg.libXext
    xorg.libXfixes
    xorg.libXrandr
    xorg.libxcb
    xorg.libxshmfence
    zlib
  ]
  ++ runtimeLibs;

  # The Intiface engine's SDL uses Steam's library when it is there: nothing
  # Funsy needs.
  autoPatchelfIgnoreMissingDeps = [ "libsteam_api.so" ];

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/funsy $out/bin $out/lib/udev/rules.d $out/share/icons/hicolor/512x512/apps
    cp -r . $out/share/funsy
    mv $out/share/funsy/udev/*.rules $out/lib/udev/rules.d/
    rmdir $out/share/funsy/udev
    cp resources/icon.png $out/share/icons/hicolor/512x512/apps/funsy.png

    makeWrapper $out/share/funsy/funsy $out/bin/funsy \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath runtimeLibs} \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-wayland-ime=true}}"

    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "funsy";
      desktopName = "Funsy";
      comment = "Plays funscripts on your toys in sync with what you watch";
      exec = "funsy %U";
      icon = "funsy";
      startupWMClass = "Funsy";
      categories = [
        "AudioVideo"
        "Video"
      ];
    })
  ];

  meta = {
    description = "Plays funscripts on your toys in sync with what you watch";
    homepage = "https://funsy-app.github.io/";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    mainProgram = "funsy";
  };
}
