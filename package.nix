{
  lib,
  stdenvNoCC,
  fetchurl,
  unzip,
}:

let
  info = builtins.fromJSON (builtins.readFile ./version.json);
  inherit (info) version hashes;
  system = stdenvNoCC.hostPlatform.system;
  asset =
    if system == "aarch64-darwin" then
      "Cra.zip"
    else if system == "x86_64-darwin" then
      "Cra-Intel.zip"
    else
      throw "cra is only supported on macOS (aarch64-darwin, x86_64-darwin), not ${system}";
in
stdenvNoCC.mkDerivation {
  pname = "cra";
  inherit version;

  src = fetchurl {
    url = "https://github.com/crabrowser/cra/releases/download/v${version}/${asset}";
    hash = hashes.${system};
  };

  nativeBuildInputs = [ unzip ];

  dontPatch = true;
  dontConfigure = true;
  dontBuild = true;
  dontFixup = true;

  unpackPhase = ''
    runHook preUnpack
    # Exclude AppleDouble entries (._*) packed by `ditto -c -k`, which `unzip`
    # would otherwise leave as literal files inside the bundle and break codesign.
    unzip -q "$src" -x '._*' '*/._*' '__MACOSX/*'
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/Applications"
    cp -a Cra.app "$out/Applications/Cra.app"
    runHook postInstall
  '';

  meta = {
    description = "Open-source browser with Arc's spaces, pinned tabs and shortcuts";
    homepage = "https://crabrowser.app";
    changelog = "https://crabrowser.app/release-notes";
    license = lib.licenses.mit;
    platforms = lib.platforms.darwin;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
