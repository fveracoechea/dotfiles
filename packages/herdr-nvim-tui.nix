{
  autoPatchelfHook,
  fetchFromGitHub,
  fetchurl,
  git,
  lib,
  makeWrapper,
  neovim,
  procps,
  stdenv,
  stdenvNoCC,
  zlib,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "herdr-nvim-tui";
  version = "1.3.1";

  src = fetchFromGitHub {
    owner = "ChmaraX";
    repo = "herdr-nvim";
    rev = "88a68c77fe82476bdfcba39d36c3fa37109f35a8";
    hash = "sha256-/026mNSbhZIAMJeNdSsbi9vhUuQEfdjqI99QzKAHW6w=";
  };
  binary = fetchurl {
    url = "https://github.com/ChmaraX/herdr-nvim/releases/download/v${finalAttrs.version}/herdr-nvim-x86_64-unknown-linux-gnu";
    hash = "sha256-41tbpzmJzyAmLaz8i/tOytBgSJ2eO+o77v9fWELY1xg=";
  };

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
  ];
  buildInputs = [
    stdenv.cc.cc.lib
    zlib
  ];
  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    root="$out/${finalAttrs.passthru.pluginPath}"
    install -Dm644 herdr-plugin.toml "$root/herdr-plugin.toml"
    cp -r doc lua plugin "$root/"
    install -Dm755 "$binary" "$root/bin/herdr-nvim"
    wrapProgram "$root/bin/herdr-nvim" --prefix PATH : ${
      lib.makeBinPath [
        git
        neovim
        procps
      ]
    }
    mkdir -p "$out/bin"
    ln -s "$root/bin/herdr-nvim" "$out/bin/herdr-nvim"
    runHook postInstall
  '';

  passthru.pluginPath = "share/herdr/plugins/chmarax.herdr-nvim";

  meta = {
    description = "Persistent Neovim sidebar and file picker for Herdr";
    homepage = "https://github.com/ChmaraX/herdr-nvim";
    license = lib.licenses.mit;
    mainProgram = "herdr-nvim";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
