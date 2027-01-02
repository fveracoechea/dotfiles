{
  bash,
  fetchFromGitHub,
  git,
  lib,
  makeWrapper,
  rustPlatform,
}:
rustPlatform.buildRustPackage {
  pname = "diffbandit";
  version = "0.3.0-unstable-2026-12-30";

  src = fetchFromGitHub {
    owner = "CoreyKaylor";
    repo = "diffbandit";
    rev = "f2539eeb49083a1b60d0df84feb745fa71532036";
    hash = "sha256-7zr6pESA5OtHE6pLPpvw9Je0wniwjNj51UBBo1MJv7o=";
  };
  cargoLock.lockFile = ./diffbandit-Cargo.lock;

  nativeBuildInputs = [ makeWrapper ];
  nativeCheckInputs = [ git ];

  postPatch = ''
    cp ${./diffbandit-Cargo.lock} Cargo.lock
    substituteInPlace crates/diffbandit-tui/src/app.rs \
      --replace-fail '#!/usr/bin/env bash' '#!${lib.getExe bash}'
  '';

  postInstall = ''
    test -f "$out/lib/libdiffbandit_ffi.so"
    wrapProgram "$out/bin/diffbandit" --prefix PATH : ${lib.makeBinPath [ git ]}
  '';

  meta = {
    description = "Terminal diff viewer and Git workbench";
    homepage = "https://github.com/CoreyKaylor/diffbandit";
    license = lib.licenses.asl20;
    mainProgram = "diffbandit";
    platforms = lib.platforms.linux;
  };
}
