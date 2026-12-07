{ inputs, outputs, lib, pkgs, ... }:
{
  imports = [
    ./base
    ./features/auth
    ./features/desktop/alacritty
    #./features/desktop/gnome
    ./features/desktop/hyprland
    ./features/devtools
    ./features/productivity
    ./features/desktop/channels
    ./features/desktop/electronics
    ./features/desktop/gaming # Wine apps
    ./features/pass
    ./features/nfs

    ./features/extra/cad.nix
    ./features/extra/mathematica.nix
    ./features/llm/default.nix
  ];

  home = {
    # FIXME: Inherit variables
    username = builtins.getEnv "USER";
    homeDirectory = /. + builtins.getEnv "HOME";
    user-info = {
      username      = "cristi";
      hostName      = "w9098";
      fullName      = "Cristian Bourceanu";
      email         = "v.c.bourceanu@sms.ed.ac.uk";
      github        = "crisbour";
      #gitlab        = "s2703496";
      gpg.enable    = true;
      gpg.masterKey = "0xAEF4A543011E8AC1";
      gpg.signKey   = "0xA6307A244F3BD76D";
      # FIXME: Extract has_gui from nixos/host config instead
      has_gui      = true;
    };
  };

  home.packages = with pkgs; [
    # WARN: I only need this for Fusion360, perhaps isolate it more specifically in the top config
    flatpak
  ];

  # Monitors setups
  #hl.monitor({output="DP-2", mode="preferred", position="1920x1080", transform=1, scale=1})
  #hl.monitor({output="DP-3", mode="preferred", position="1080x0", scale=1})

}
