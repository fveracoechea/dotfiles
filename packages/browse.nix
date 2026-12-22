{
  fetchurl,
  lib,
  stdenvNoCC,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "browse";
  version = "0.5.1";

  src = fetchurl {
    url = "https://anoma.ly/release/browse/files/d83a9c58e1e87862627752d72f4998d62f382baa3e39145af7e001b42d0b2845/opencode-browse-linux-x64-musl-${finalAttrs.version}.tgz";
    hash = "sha256-2DqcWOHoeGJid1LXL0mY1i84K6o+ORRa9+ABtC0LKEU=";
  };

  sourceRoot = "package";
  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 bin/browse "$out/bin/browse"
    install -Dm644 LICENSE "$out/share/licenses/browse/LICENSE"
    runHook postInstall
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    test "$("$out/bin/browse" --version)" = "${finalAttrs.version}"
    "$out/bin/browse" tools > /dev/null
    runHook postInstallCheck
  '';

  meta = {
    description = "MCP server and relay for controlling a real Chromium browser";
    homepage = "https://github.com/anomalyco/browse";
    license = lib.licenses.mit;
    mainProgram = "browse";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
