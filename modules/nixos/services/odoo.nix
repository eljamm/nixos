{
  services.odoo = {
    enable = true;
    autoInit = true;
    # autoInitExtraFlags = [ "--without-demo=all" ];

    # prevent the module from creating an nginx vhost on :80
    domain = null;

    settings.options.proxy_mode = true;
  };

  services.caddy.virtualHosts."http://odoo.localhost".extraConfig = ''
    reverse_proxy 127.0.0.1:8069
  '';
}
