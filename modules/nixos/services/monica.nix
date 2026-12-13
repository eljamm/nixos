{
  config,
  ...
}:

let
  servicePort = 18123;
in

{
  services.monica = {
    enable = true;
    hostname = "monica.localhost";
    appURL = "http://monica.localhost";

    nginx = {
      forceSSL = false;
      enableACME = false;
      listen = [
        {
          addr = "0.0.0.0";
          port = servicePort;
        }
      ];
    };

    appKeyFile = "/run/credentials/monica-setup.service/monica_appkey";
  };

  services.caddy.virtualHosts."https://monica.localhost".extraConfig = ''
    tls internal
    reverse_proxy http://127.0.0.1:${toString servicePort}
  '';

  systemd.services.monica-setup.serviceConfig.LoadCredential =
    "monica_appkey:/etc/credstore/monica.secret";
}
