{ config, pkgs, lib, ... }:
let
  TERM = "xterm-256color";
in
{
  home.packages = with pkgs; [
    screen
  ];
  programs.tmux = {
    enable = true;
    shortcut = "b";
    baseIndex = 1;
    escapeTime = 0;
    historyLimit = 10000;
    keyMode = "vi";
    terminal = TERM;
    mouse = true;
    plugins = with pkgs; [
      tmuxPlugins.yank
    ];
    extraConfig = ''
      set-option -g default-shell ${pkgs.zsh}/bin/zsh
      set-option -sa terminal-features ',${TERM}:RGB'
    '' + lib.strings.fileContents ./tmux.conf;
  };
}
