{
  services.homescreen = {
    enable = true;
    cli.enable = true;

    tv = {
      host = "10.0.0.207";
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
