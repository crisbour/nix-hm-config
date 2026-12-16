{
  pkgs,
  config,
  lib,
  ...
}:
{
  programs.wireshark = {
    enable = true;
    usbmon.enable = true;
    dumpcap.enable = true;
  };

  boot.kernelModules = [
    "usbmon"
  ];

  users.users."cristi".extraGroups = [ "wireshark" ];
}
