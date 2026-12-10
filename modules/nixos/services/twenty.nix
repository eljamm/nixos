{
  config,
  ...
}:
{
  services.twenty = {
    enable = true;
    port = 56499;
    serverUrl = "http://twenty.localhost";
    encryptionKeyFile = "/etc/credstore/twenty.secret";
  };

  services.caddy = {
    enable = true;
    virtualHosts."http://twenty.localhost" = {
      extraConfig = ''
        reverse_proxy http://127.0.0.1:${toString config.services.twenty.port}
      '';
    };
  };
}
