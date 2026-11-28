{
  username,
  pkgsUnstable,
  ...
}:
{
  # https://github.com/nix-community/nh
  programs.nh = {
    enable = true;
    flake = "/home/${username}/nixos";
    package = pkgsUnstable.nh;
  };
}
