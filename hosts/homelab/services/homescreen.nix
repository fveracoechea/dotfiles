let
  tvSsh = import ../../shared/lg-c3.nix;
in
{
  programs.ssh.extraConfig = ''
    Host lg-c3
      HostName ${tvSsh.HostName}
      User ${tvSsh.User}
      Port ${toString tvSsh.Port}
      StrictHostKeyChecking yes
  '';

  services.homescreen = {
    enable = true;
    cli = {
      enable = true;
      installGlobal = false;
    };

    tv = {
      host = "lg-c3";
      profile.privacy.promotions = false;
    };

    caddy = {
      enable = true;
      domain = "homescreen.veracoechea.com";
      allowedNetworks = [ "10.0.0.0/24" ];
      certificateFile = "/var/lib/acme/veracoechea.com/fullchain.pem";
      keyFile = "/var/lib/acme/veracoechea.com/key.pem";
    };
  };
}
