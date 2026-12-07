# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ inputs, outputs, pkgs, lib, config, ... }:

{
  imports =
    [
        inputs.home-manager.nixosModules.home-manager
        #<home-manager/nixos>
        ./locale.nix
    ]
    ++ (builtins.attrValues outputs.nixosModules);

  home-manager.useGlobalPkgs = true;
  home-manager.extraSpecialArgs = {
    inherit inputs outputs;
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # Enable firmware update service
  services.fwupd.enable = true;


  # TODO: Make prebuild binaries work in NixOS
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc
      stdenv.cc.cc.lib
      zlib
      fontconfig
      fuse3
      openssl
      curl
      SDL2

      # xorg
      libx11
      libxi
      libxkbcommon
      libxext
      libxcursor
      libxrandr
      libxinerama

      libGL
      glfw
      freetype
      libpng
      openssl
      openssl.dev
      libusb1
      gusb
      # Add any missing dynamic libraries for unpackaged programs
      # here, NOT in environment.systemPackages
    ];
  };

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    # Found out more about how to configure virt-manager at: https://nixos.wiki/wiki/Virt-manager
    gnupg
    coreutils
    pciutils
    qemu
    qemu_kvm
    tcpdump
    vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    virt-manager
  ];

  # Enable flakes and nix-command
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    trusted-users = [ "cristi" "@wheel" ];
    # System-level builds use the default cache.nixos.org
    substituters = [
      "https://nix-community.cachix.org https://cache.nixos.org"
    ];
    trusted-substituters = [
      "https://nix-community.cachix.org"
    ];
    trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
    ];
  };
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 1w";
  };

  # Periodically optimize storage
  # https://nixos.wiki/wiki/Storage_optimization#Automatic
  # You can also manually optimize the store via:
  #    nix-store --optimise
  nix.optimise.automatic = true;


  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  programs.mtr.enable = true;

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  networking.firewall.allowedTCPPortRanges = [
    # KDE Connect
    { from = 1714; to = 1764; }
  ];
  networking.firewall.allowedUDPPortRanges = [
    # KDE Connect
    { from = 1714; to = 1764; }
  ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.05"; # Did you read the comment?

  # kernel module for forwarding to container to work
  boot.kernelModules = [ "nf_nat_ftp" ];
  boot.supportedFilesystems = [ "exfat" ];

}
