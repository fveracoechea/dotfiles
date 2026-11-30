{ lib, pkgs, ... }:
let
  version = "3.12.0";
  src = pkgs.fetchFromGitHub {
    owner = "zwave-js";
    repo = "zwave-js-server";
    rev = version;
    hash = "sha256-jhHeQfWtDPEnSdA9/s6p04f++3JHMeC/AWsGNgWpv9o=";
  };
in
{
  services.zwave-js = {
    enable = true;
    serialPort = "/dev/serial/by-id/usb-Silicon_Labs_CP2105_Dual_USB_to_UART_Bridge_Controller_00D9B441-if01-port0";
    secretsConfigFile = "/var/lib/zwave-js/secrets.json";

    # Backport nixpkgs #586071: Home Assistant's Z-Wave client requires schema 52.
    package = lib.mkIf (lib.versionOlder pkgs.zwave-js-server.version version) (
      pkgs.zwave-js-server.overrideAttrs (old: {
        inherit version src;
        npmDeps = pkgs.fetchNpmDeps {
          inherit src;
          name = "${old.pname}-${version}-npm-deps";
          hash = "sha256-BirJSLT6HbdD78RmS1Vyq+g4j0x4K8nKEdWeGDz+L3k=";
        };
        meta = old.meta // {
          changelog = "https://github.com/zwave-js/zwave-js-server/releases/tag/${version}";
        };
      })
    );
  };
}
