{
  inputs,
  system,
  ...
}:
let
  spicetify = inputs.spicetify-nix;
  spicePkgs = spicetify.legacyPackages.${system};
in
{
  imports = [ spicetify.nixosModules.default ];

  programs.spicetify = {
    enable = true;
    theme = spicePkgs.themes.catppuccin;
    colorScheme = "macchiato";
    enabledExtensions = with spicePkgs.extensions; [
      adblock
      autoSkipVideo
      aiBandBlocker
      # beautifulLyrics # PERF: high CPU usage
      bookmark
      catJamSynced
      fullAppDisplay
      hidePodcasts
      keyboardShortcut
      loopyLoop
      popupLyrics
      romajiConvert
      shuffle # shuffle+ (special characters are sanitized out of ext names)
      skipOrPlayLikedSongs
      sortPlay
      # spicyLyrics
    ];
  };
}
