{
  lib,
  fetchurl,
  appimageTools,
  nix-update-script,
  widevine-cdm,
  enableWideVine ? false,
}: let
  repo = "https://github.com/imputnet/helium-linux";
in
  appimageTools.wrapAppImage rec {
    pname = "helium";
    version = "0.23.4.1";

    src = appimageTools.extract {
      inherit pname version;
      src = fetchurl {
        url = "${repo}/releases/download/${version}/helium-${version}-x86_64.AppImage";
        hash = "sha256-6ZR36v3U5pecXNxpZRzKapBGi9h7g8PgeKO6KVoDaZs=";
      };

      postExtract =
        lib.optionalString enableWideVine
        ''
          mkdir -p $out/opt/helium/WidevineCdm
          cp -a ${widevine-cdm}/share/google/chrome/WidevineCdm/* $out/opt/helium/WidevineCdm/
        '';
    };

    passthru.updateScript = nix-update-script {
      attrPath = "helium";
      extraArgs = ["--system" "x86_64-linux" "--flake" "--url" repo];
    };

    extraInstallCommands = ''
      mkdir -p "$out/share/applications"
      mkdir -p "$out/share/lib/helium"
      cp -r ${src}/opt/helium/locales "$out/share/lib/helium"
      cp -r ${src}/usr/share/* "$out/share"
      cp "${src}/${pname}.desktop" "$out/share/applications/"
      substituteInPlace "$out/share/applications/${pname}.desktop" \
        --replace-fail 'Exec=helium %U' 'Exec=${meta.mainProgram} %U'
    '';

    meta = {
      sourceProvenance = with lib.sourceTypes; [binaryNativeCode];
      description = "Private, fast, and honest web browser based on Chromium";
      homepage = "https://github.com/imputnet/helium-chromium";
      changelog = "https://github.com/imputnet/helium-linux/releases/tag/${version}";
      platforms = ["x86_64-linux"];
      license =
        if enableWideVine
        then lib.licenses.unfree
        else lib.licenses.gpl3;
      mainProgram = "helium";
    };
  }
