{
  self,
  inputs,
  system,
  devLib,
  pkgsCustom,
  pkgsUnstable,
  lazy-app,
  ...
}:
let
  devArgs = {
    inherit
      self
      inputs
      system
      pkgsCustom
      pkgsUnstable
      lazy-app
      devLib
      ;
  };
in
{
  joker = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      inputs.agenix.nixosModules.default
      self.nixosModules.default
      self.nixosModules.apps.gaming.default
      self.nixosModules.apps.screen-capture
      self.nixosModules.apps.spicetify
      self.nixosModules.audio.musnix
      self.nixosModules.desktops.gnome.default
      self.nixosModules.desktops.hyprland.default
      self.nixosModules.development.rust
      self.nixosModules.development.containers.podman
      self.nixosModules.scripts.default
      self.nixosModules.services.anki
      self.nixosModules.services.blocky
      self.nixosModules.services.dolibarr
      self.nixosModules.services.firefly-iii
      self.nixosModules.services.forgejo
      self.nixosModules.services.keyd
      self.nixosModules.services.misc
      self.nixosModules.services.monica
      self.nixosModules.services.mumble
      self.nixosModules.services.ncro
      self.nixosModules.services.odoo
      self.nixosModules.services.paperless
      self.nixosModules.services.printing
      self.nixosModules.services.smtp.mailpit
      self.nixosModules.services.super-productivity
      self.nixosModules.services.twenty
      self.nixosModules.system.packages
      self.nixosModules.system.virtualisation
      self.homeModules.users.kuroko
      ./joker
    ];
    specialArgs = devArgs // {
      username = "kuroko";
    };
  };

  navi = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      inputs.agenix.nixosModules.default
      self.nixosModules.default
      self.nixosModules.development.containers.podman
      self.nixosModules.services.anki
      self.nixosModules.services.media
      self.nixosModules.system.packages
      self.homeModules.users.navi
      ./navi
    ];
    specialArgs = devArgs // {
      username = "navi";
    };
  };

  arsene = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      self.nixosModules.tools.ccache
      self.nixosModules.services.nh
      self.nixosModules.system.packages
      self.nixosModules.services.searx
      ./arsene
    ];
    specialArgs = devArgs // {
      username = "arsene";
    };
  };

  mona = null;
}
