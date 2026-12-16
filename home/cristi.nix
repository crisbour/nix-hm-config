{ inputs, outputs, lib, pkgs, ... }:
{
  imports = [
    ./base
    ./features/auth
    #./features/desktop/alacritty.nix
    #./features/desktop/gnome
    ./features/desktop/hyprland
    ./features/devtools
    ./features/productivity
    ./features/desktop/channels
    ./features/desktop/electronics
    ./features/pass
    #./features/nfs

    # Extra tools
    ./features/extra/wine.nix
    ./features/extra/cad.nix
    #./features/extra/mathematica.nix
    ./features/llm

    # Services
    ./services/system/power-monitor.nix
    ./services/media/playerctl.nix
  ];

  home = {
    # FIXME: Inherit variables
    username = builtins.getEnv "USER";
    homeDirectory = /. + builtins.getEnv "HOME";
    user-info = {
      username      = "cristi";
      hostName      = "promax";
      fullName      = "Cristi Bourceanu";
      email         = "bourceanu.cristi@gmail.com";
      github        = "crisbour";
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
    easyeffects
  ];

  home.file.".ssh/config".force = true;
  home.activation = {
    # https://github.com/nix-community/home-manager/issues/322
    fixSshPermissions = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      run install -d -m 0700 "$HOME/.ssh"
      if [ -L "$HOME/.ssh/config" ]; then
        src="$(readlink -f "$HOME/.ssh/config")"
        if [ -f "$src" ]; then
          run rm -f "$HOME/.ssh/config"
          run install -m600 "$src" "$HOME/.ssh/config"
        fi
      fi
    '';
  };
}
