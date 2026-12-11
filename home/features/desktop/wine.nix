{ pkgs, ... }:
{
  imports = [
    ./common
  ];

  home.packages = with pkgs; [
    wineWow64Packages.waylandFull

    winetricks

    blender
  ];
}
