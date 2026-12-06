{ config, pkgs, ... }:

let
  port = 5580;
  interface = "enp2s0";
in
{
  services.matter-server = {
    enable = true;
    port = port;
    extraArgs.primary-interface = interface;
  };
  # Open mDNS on firewall for the matter server
  networking.firewall.allowedUDPPorts = [ 5353 ];
}

