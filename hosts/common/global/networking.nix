{ lib, ... }:
{
  networking.networkmanager = {
    enable = true;
    dns = "systemd-resolved";
  };

  services.resolved = {
    enable = true;
    settings.Resolve = lib.mkDefault {
      Domains = [
        # TODO: consider implementing this native package; it's kind of trash though
        # TODO: refactor so the hostname is auto-prefixed in this global config
        "45.90.28.0#c49352.dns.nextdns.io"
        "2a07:a8c0::#c49352.dns.nextdns.io"
        "45.90.30.0#c49352.dns.nextdns.io"
        "2a07:a8c1::#c49352.dns.nextdns.io"
      ];
      DNSOverTLS = true;
      DNSSEC = false; # because NextDNS handles this
      FallbackDNS = [
        "149.112.112.112" # These are all Quad9
        "9.9.9.9"
        "2620:fe::9"
        "2620:fe::fe"
      ];
    };
  };

  networking.hosts = {
    # example: "0.0.0.0" = [ "site-to-block.net" ];
    "192.168.1.100" = [ "monolith" ];
    "192.168.1.101" = [ "bladerunner" ];
  };

  services.mullvad-vpn = {
    enable = true;
    enableEarlyBootBlocking = true;
    enableExcludeWrapper = false;
  };

  services.openssh = {
    enable = true;
    ports = [ 22 ];
    settings = {
      PasswordAuthentication = true;
      PermitRootLogin = "no";
    };
  };

  # Open ports in the firewall.
  networking.firewall = {
    allowedTCPPorts = [
      22 # ssh
      5577 # spotify zeroconf
    ];
    allowedUDPPorts = [
      5353 # mDNS - required for spotify device discovery
    ];
  };
}
