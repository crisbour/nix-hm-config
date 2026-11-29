{ config, ... }:
{
  sops.secrets = {
    "syncthing/password" = {
      sopsFile = ../../../secrets/secrets.yaml;
    };
  };
  services = {
    syncthing = {
      enable = true;
      group = "users";
      user = "cristi";
      #dataDir = "/home/cristi/Documents";    # Default folder for new synced folders
      #configDir = "/home/cristi/Documents/.config/syncthing";   # Folder for Syncthing settings and keys
      # If it still doens't work, try this approach to prevent syncing configs:
      # https://github.com/firecat53/nixos/blob/c0821e1597a7174cc5a862bf58e336793c47c4ad/hosts/office/services/syncthing.nix
      dataDir = "/home/cristi/.local/state/syncthing";    # Default folder for new synced folders
      configDir = "/home/cristi/.config/syncthing";

      overrideDevices = true;     # overrides any devices added or deleted through the WebUI
      overrideFolders = true;     # overrides any folders added or deleted through the WebUI

       # Open necessary ports for Syncthing
      openDefaultPorts = true;

      guiAddress = "w9098.hyena-royal.ts.net:8384";
      settings.gui = {
        user = "cristi";
        #password = "${config.sops.placeholder."syncthing/password"}";
        passwordFile = config.sops.secrets."syncthing/password".path;
        #insecureSkipHostcheck = true;
      };

      # Declarative device and folder configuration
      settings = {
        devices = {
          "promax" = { id = "5J7Z7W6-HIZ2N26-XGPSVK3-NX4BNE4-IX5I2AH-YCCIRLO-EITPJ6O-3YSB6AV"; };
          "w6725" = { id = "R6SL2VX-A33N6GM-JK6ZILY-IQI4CO6-IG54KC7-ZPZOFSK-J5UJQZD-XAWYHAO"; };
          #"w9098" = { id = "ZXJRZV4-ZLEGFRF-4DHGLFV-DYIBCFJ-K7JEYDQ-KBHZFKI-M4PYZ65-7LJVIQX"; };
        };

        folders = {
          "Documents" = {
            path = "/home/cristi/Documents";
            devices = [ "w6725" "promax" ];
          };
        };
      };
    };
  };

  # Override the systemd service to add restart behavior
  systemd.services."syncthing" = {
    serviceConfig = {
      Restart = "on-failure";      # Restart on failure
      RestartSec = "30s";          # Wait 30 seconds before restarting
      StartLimitBurst = 5;         # Allow 5 restarts
      StartLimitIntervalSec = 300;  # within 5 minutes
    };
  };

  networking.firewall.allowedTCPPorts = [ 8384 ];
}
