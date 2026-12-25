{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  dpkg,
  squashfs-tools,
  wrapGAppsHook3,
  qt6,

  alsa-lib,
  at-spi2-atk,
  at-spi2-core,
  atk,
  cairo,
  cups,
  curl,
  dbus,
  expat,
  flac,
  fontconfig,
  freetype,
  gdk-pixbuf,
  glib,
  gtk3,
  gtk4,
  harfbuzzFull,
  libdrm,
  libgbm,
  libglvnd,
  libnotify,
  libopus,
  libpulseaudio,
  libuuid,
  libva,
  libx11,
  libxcb,
  libxcomposite,
  libxcursor,
  libxdamage,
  libxext,
  libxfixes,
  libxi,
  libxkbcommon,
  libxkbfile,
  libxrandr,
  libxrender,
  libxscrnsaver,
  libxshmfence,
  libxtst,
  nspr,
  nss,
  pango,
  pipewire,
  snappy,
  systemd,
  vulkan-loader,
  wayland,
  xdg-utils,
  commandLineArgs ? "",
}: let
  ffmpegCodecs = stdenv.mkDerivation {
    pname = "yandex-browser-ffmpeg-codecs";
    version = "0-unstable-2026-08-25";

    src = fetchurl {
      url = "https://api.snapcraft.io/api/v1/snaps/download/XXzVIXswXKHqlUATPqGCj2w2l7BxosS8_124.snap";
      hash = "sha256-g/1fzpzHrLje6VAhYiaOVMRAMLB8JbrdWW6mU/C4HQo=";
    };

    nativeBuildInputs = [squashfs-tools];

    unpackPhase = ''
      unsquashfs -dest . "$src" "chromium-ffmpeg-git-2026-08-25/chromium-ffmpeg/libffmpeg.so"
    '';

    installPhase = ''
      install -vD "chromium-ffmpeg-git-2026-08-25/chromium-ffmpeg/libffmpeg.so" "$out/lib/libffmpeg.so"
    '';
  };
in
  stdenv.mkDerivation (finalAttrs: {
    pname = "yandex-browser-stable";
    version = "26.11.1.1112-1";

    src = fetchurl {
      url = "https://repo.yandex.ru/yandex-browser/deb/pool/main/y/yandex-browser-stable/yandex-browser-stable_${finalAttrs.version}_amd64.deb";
      hash = "sha256-7lbuNDxJqzNxl94jQ/99YBIZ15u96TDPjbXYkHEE7GI=";
    };

    nativeBuildInputs = [
      autoPatchelfHook
      dpkg
      wrapGAppsHook3
    ];

    buildInputs = [
      (lib.getLib stdenv.cc.cc)
      alsa-lib
      at-spi2-atk
      at-spi2-core
      atk
      cairo
      cups
      curl
      dbus
      expat
      flac
      fontconfig.lib
      freetype
      gdk-pixbuf
      glib
      gtk3
      gtk4
      harfbuzzFull
      libdrm
      libgbm
      libglvnd
      libnotify
      libopus
      libuuid
      libva
      libx11
      libxcb
      libxcomposite
      libxcursor
      libxdamage
      libxext
      libxfixes
      libxi
      libxkbcommon
      libxkbfile
      libxrandr
      libxrender
      libxscrnsaver
      libxshmfence
      libxtst
      nspr
      nss
      pango
      snappy
      systemd
      qt6.qtbase
    ];

    autoPatchelfIgnoreMissingDeps = [
      "libQt5Core.so.5"
      "libQt5Gui.so.5"
      "libQt5Widgets.so.5"
    ];

    runtimeDependencies = map lib.getLib [
      curl
      ffmpegCodecs
      libglvnd
      libpulseaudio
      libva
      pipewire
      systemd
      vulkan-loader
      wayland
    ];

    dontWrapQtApps = true;

    unpackPhase = ''
      runHook preUnpack
      dpkg-deb --fsys-tarfile "$src" | tar -x --no-same-permissions --no-same-owner
      runHook postUnpack
    '';

    installPhase = ''
      runHook preInstall

      mkdir -p "$out/bin" "$out/opt" "$out/share"
      cp -r opt/yandex "$out/opt/"
      cp -r usr/share/* "$out/share/"

      for desktop in "$out"/share/applications/*.desktop; do
        if [ -f "$desktop" ]; then
          substituteInPlace "$desktop" \
            --replace-quiet "/usr/bin/yandex-browser-stable" "$out/bin/yandex-browser-stable" \
            --replace-quiet "/usr/bin/yandex-browser" "$out/bin/yandex-browser" \
            --replace-quiet "/opt/yandex/browser/yandex-browser" "$out/bin/yandex-browser"
        fi
      done

      if [ -f "$out/share/gnome-control-center/default-apps/yandex-browser.xml" ]; then
        substituteInPlace "$out/share/gnome-control-center/default-apps/yandex-browser.xml" \
          --replace-quiet "/opt/" "$out/opt/"
      fi

      for icon in "$out"/opt/yandex/browser/product_logo_*.png; do
        if [ -f "$icon" ]; then
          size="$(basename "$icon" | sed -E 's/product_logo_([0-9]+)\.png/\1/')"
          mkdir -p "$out/share/icons/hicolor/''${size}x''${size}/apps"
          ln -sf "$icon" "$out/share/icons/hicolor/''${size}x''${size}/apps/yandex-browser.png"
        fi
      done

      ln -sf "${ffmpegCodecs}/lib/libffmpeg.so" "$out/opt/yandex/browser/libffmpeg.so"

      ln -sf "$out/opt/yandex/browser/yandex-browser" "$out/bin/yandex-browser-stable"
      ln -sf "$out/bin/yandex-browser-stable" "$out/bin/yandex-browser"

      runHook postInstall
    '';

    preFixup = ''
      gappsWrapperArgs+=(
        --prefix PATH : "${lib.makeBinPath [xdg-utils]}"
        ${lib.optionalString (commandLineArgs != "") "--add-flags ${lib.escapeShellArg commandLineArgs}"}
      )
    '';

    meta = {
      description = "Yandex Web Browser";
      homepage = "https://browser.yandex.com/";
      license = lib.licenses.unfree;
      sourceProvenance = with lib.sourceTypes; [binaryNativeCode];
      platforms = ["x86_64-linux"];
      mainProgram = "yandex-browser";
    };
  })
