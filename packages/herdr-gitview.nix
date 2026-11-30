{
  autoPatchelfHook,
  fetchFromGitHub,
  fetchurl,
  git,
  lib,
  makeWrapper,
  neovim,
  stdenv,
  stdenvNoCC,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "herdr-gitview";
  version = "0.6.0";

  src = fetchFromGitHub {
    owner = "ChmaraX";
    repo = "herdr-gitview";
    rev = "f69e71bbbb53237c27d8282c1d4a95d11380daf1";
    hash = "sha256-TMNepzANCA0YWphvN0hFt+f/bOgdjqYppBzUF/aq+x4=";
  };
  binary = fetchurl {
    url = "https://github.com/ChmaraX/herdr-gitview/releases/download/v${finalAttrs.version}/herdr-gitview-v${finalAttrs.version}-x86_64-unknown-linux-gnu.tar.gz";
    hash = "sha256-wQwvElM6vzCg+m/RQnO20MTLRVfFM3XNPHMhh/b97ZE=";
  };

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
  ];
  buildInputs = [ stdenv.cc.cc.lib ];
  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    root="$out/${finalAttrs.passthru.pluginPath}"
    install -Dm644 herdr-plugin.toml "$root/herdr-plugin.toml"
    install -Dm755 herdr/run.sh "$root/herdr/run.sh"
    tar -xzf "$binary" herdr-gitview
    install -Dm755 herdr-gitview "$root/bin/herdr-gitview"
    wrapProgram "$root/bin/herdr-gitview" --prefix PATH : ${
      lib.makeBinPath [
        git
        neovim
      ]
    }
    mkdir -p "$out/bin"
    ln -s "$root/bin/herdr-gitview" "$out/bin/herdr-gitview"
    runHook postInstall
  '';

  passthru.pluginPath = "share/herdr/plugins/chmarax.gitview";

  meta = {
    description = "Git diff, history, and staging view for Herdr";
    homepage = "https://github.com/ChmaraX/herdr-gitview";
    license = lib.licenses.mit;
    mainProgram = "herdr-gitview";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
