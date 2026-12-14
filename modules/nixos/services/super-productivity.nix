{
  inputs,
  config,
  pkgsCustom,
  ...
}:

let
  hostName = "superproductivity.localhost";
  hostURL = "https://${hostName}";
in

{
  imports = [
    # See: https://github.com/eljamm/nixpkgs-custom/tree/0514df0ae5/modules
    inputs.nixpkgs-custom.nixosModules.super-productivity
    inputs.nixpkgs-custom.nixosModules.super-sync-server
  ];

  services.super-productivity = {
    enable = true;
    package = pkgsCustom.super-productivity-web;
    webserver = "caddy";
    virtualHost = hostURL;

    syncServer = {
      enable = true;
      publicUrl = hostURL;
    };
  };

  services.super-sync-server = {
    enable = true;
    openFirewall = true;
    package = pkgsCustom.super-sync-server;
    jwtSecretFile = config.age.secrets.super_sync_server.path;
    publicUrl = hostURL;

    smtp = {
      host = "127.0.0.1";
      port = 1025;
      secure = false;
      from = ''"SuperSync" <noreply@${hostName}>'';
    };
  };

  networking.extraHosts = "127.0.0.1 ${hostName}";
}
