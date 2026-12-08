{
  pkgs,
  lib,
  config,
  ...
}:
let
  script = pkgs.writeShellScript "power_monitor.sh" (builtins.readFile ./power_monitor.sh);

  dependencies = with pkgs; [
    coreutils
    config.wayland.windowManager.hyprland.package
    power-profiles-daemon
    inotify-tools
    libnotify
    jaq
  ];
in
{
  # Power state monitor. Switches Power profiles based on charging state.
  # Plugged in - performance
  # Unplugged - power-saver
  systemd.user.services.power-monitor = {
    Unit = {
      Description = "Power Monitor";
      After = [ "power-profiles-daemon.service" ];
    };

    Service = {
      Environment = "PATH=/run/wrappers/bin:${lib.makeBinPath dependencies}";
      Type = "simple";
      ExecStart = script;
      Restart = "on-failure";
    };

    Install.WantedBy = [ "default.target" ];
  };
}
