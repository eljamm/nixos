# See: https://github.com/catppuccin/nix/blob/03f1745409/modules/home-manager/fzf.nix#L18

{
  config,
  lib,
  ...
}:

let
  cfg = config.catppuccin;
  palette = (lib.importJSON "${cfg.sources.palette}/palette.json").${cfg.flavor}.colors;
  accent = "red";
in

{
  programs.fzf.colors = lib.mapAttrs (_: c: palette.${c}.hex) {
    "bg+" = "surface0";
    bg = "base";
    spinner = "rosewater";
    hl = accent;
    fg = "text";
    header = accent;
    info = accent;
    pointer = accent;
    marker = accent;
    "fg+" = "text";
    prompt = accent;
    "hl+" = accent;
  };
}
