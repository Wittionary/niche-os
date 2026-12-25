{
  config,
  ...
}:{
  # You can import other NixOS modules here
  imports = [
    ./hardware-configuration.nix
    ../common/global

    ../common/features/deploy.nix

    ../common/services/container-hosted.nix
    ../common/services/forgejo.nix
    ../common/services/github-runner.nix
    ../common/services/llama.nix
    ../common/services/prometheus.nix
    ../common/services/reticulum.nix
    ../common/services/xmpp.nix
  ];

  networking = {
    hostName = "monolith";
  };
  services.resolved = {
    settings.Resolve = {
      Domains = [
        # TODO: consider implementing this native package; it's kind of trash though
        "45.90.28.0#${config.networking.hostName}-c49352.dns.nextdns.io"
        "2a07:a8c0::#${config.networking.hostName}-c49352.dns.nextdns.io"
        "45.90.30.0#${config.networking.hostName}-c49352.dns.nextdns.io"
        "2a07:a8c1::#${config.networking.hostName}-c49352.dns.nextdns.io"
      ];
    };
  };

  # graphics card stuff
  hardware = {
    graphics = {
      enable = true;
      enable32Bit = true;
    };
  };

  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  system.stateVersion = "26.05";
}
