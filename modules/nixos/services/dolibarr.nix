{
  lib,
  ...
}:

let
  servicePort = 42687;
  hostname = "dolibarr.localhost";
in

{
  services.dolibarr = {
    enable = true;
    domain = hostname;
    database.type = "postgresql";

    nginx = {
      enableACME = false;
      forceSSL = false;
      listen = [
        {
          addr = "0.0.0.0";
          port = 42687;
        }
      ];
      extraConfig = "fastcgi_read_timeout 1800s;";
    };
  };

  services.caddy.virtualHosts."http://${hostname}".extraConfig = ''
    reverse_proxy http://127.0.0.1:${toString servicePort}
  '';

  # module hardcodes https, we serve http
  services.dolibarr.settings.dolibarr_main_url_root = lib.mkForce "http://${hostname}";
}
