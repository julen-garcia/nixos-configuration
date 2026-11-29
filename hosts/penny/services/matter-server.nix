{ config, pkgs, ... }:

let
  port = 5580;
in
{
  services.matterjs-server = {
    enable = true;
    port = port;
    extraArgs = [
      "--primary-interface=enp2s0"
    ];
    bluetoothSupport = false;
  };
}
