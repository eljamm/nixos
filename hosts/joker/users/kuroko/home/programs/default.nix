{
  pkgs,
  ...
}:
{
  programs = {
    zoxide = {
      enable = true;
      options = [ "--cmd cd" ];
    };

    keychain = {
      enable = true;
      extraFlags = [
        "--eval"
        "--noask"
        "--quiet"
      ];
      keys = [ ];
    };

    # TODO: declarative config
    mangohud.enable = false;
    mangohud.settings = { };

    taskwarrior = {
      enable = true;
      package = pkgs.taskwarrior3;
    };

    starship = {
      enable = true;
      enableInteractive = false;
    };

    fzf.enable = true;
    zellij.enable = true;
  };
}
