{ config, pkgs, ... }:

let
  port = 5580;
  interface = "enp2s0";
in
{
  services.matterjs-server = {
    enable = true;
    port = port;
    extraArgs = [
      "--primary-interface=${interface}"
      "--vendorid=4939"
    ];
  };
  # Open mDNS on firewall for the matter server
  networking.firewall.allowedUDPPorts = [ 5353 ];
}

