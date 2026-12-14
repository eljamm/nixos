{
  config,
  ...
}:
{
  age.identityPaths = [
    # Post-quantum age identity, generated manually with:
    #
    #   sudo install -d -m 0700 /etc/age
    #   sudo age-keygen -o /etc/age/keys.txt
    #   sudo age-keygen -y /etc/age/keys.txt
    #   sudo chmod 0400 /etc/age/keys.txt
    #
    "/etc/age/keys.txt"
  ];

  age.secrets.grist_email.file = ../../secrets/grist_email.age;
  age.secrets.grist_session.file = ../../secrets/grist_session.age;

  age.secrets.firefly_appkey = {
    file = ../../secrets/firefly_appkey.age;
    owner = config.services.firefly-iii.user;
    group = config.services.firefly-iii.group;
    mode = "0400";
  };

  age.secrets.firefly_access_token = {
    file = ../../secrets/firefly_access_token.age;
    owner = config.services.firefly-iii-data-importer.user;
    group = config.services.firefly-iii-data-importer.group;
    mode = "0400";
  };

  age.secrets.anki_password = {
    file = ../../secrets/anki_password.age;
    mode = "0400";
  };

  age.secrets.paperless_password = {
    file = ../../secrets/paperless_password.age;
    mode = "0400";
  };

  age.secrets.twenty_encryption_key = {
    file = ../../secrets/twenty_encryption_key.age;
    mode = "0400";
  };

  age.secrets.super_sync_server = {
    file = ../../secrets/super_sync_server.age;
    mode = "0400";
  };
}
