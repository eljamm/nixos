{
  imports = [
    ./nh.nix
  ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
  };

  security.pki.certificateFiles = [
    ./caddy-root.crt
  ];

  networking.firewall.interfaces."wlp2s0".allowedTCPPorts = [
    80
    443
  ];
}
