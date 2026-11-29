# Cool other configs to look at
# - http://www.lukesmith.xyz/conf/.vimrc
# - https://github.com/thoughtstream/Damian-Conway-s-Vim-Setup
# - https://github.com/jschomay/.vim/blob/master/vimrc
# - https://github.com/jhgarner/DotFiles

{ config, pkgs, lib, ... }:
with lib; {
  imports = [
    #./clipboard.nix
    ./plugins
    #./shortcuts.nix
    ./theme.nix
  ];

  programs.neovim = {
    enable = true;

    extraConfig = concatMapStringsSep "\n\n" builtins.readFile [
      ./init.vim
      ./filetype-specific-configs.vim
    ];

    # Toggle LSP diagnostics of errors to make text readable
    initLua = ''
      -- Go to window in split views
      vim.keymap.set({'n', 'v'}, '<A-j>', '<C-w>j')
      vim.keymap.set({'n', 'v'}, '<A-k>', '<C-w>k')
      vim.keymap.set({'n', 'v'}, '<A-h>', '<C-w>h')
      vim.keymap.set({'n', 'v'}, '<A-l>', '<C-w>l')

      -- Move selected line
      vim.keymap.set("v", "<C-j>", ":m '>+1<CR>gv=gv")
      vim.keymap.set("v", "<C-k>", ":m '<-2<CR>gv=gv")


      -- LSP Diagnostics Toggle
      lsp_diagnostics_enabled = true  -- Track the state of diagnostics

      function toggle_lsp_diagnostics()
          lsp_diagnostics_enabled = not lsp_diagnostics_enabled  -- Toggle the state
          vim.diagnostic.config({
              underline = lsp_diagnostics_enabled, -- Set underline based on the state
              virtual_text = lsp_diagnostics_enabled, -- Set virtual text based on the state
              virtual_line = lsp_diagnostics_enabled, -- Set virtual line based on the state
          })
          print("LSP Diagnostics is now " .. (lsp_diagnostics_enabled and "enabled" or "disabled"))
      end

      vim.api.nvim_set_keymap('n', '<leader>td', ':lua toggle_lsp_diagnostics()<CR>', { noremap = true, silent = true })
    '';

    viAlias = true;
    vimAlias = true;
    vimdiffAlias = true;

    withPython3 = true;
    withNodeJs = true;
    withRuby = true;
  };

  # TODO:Add spelling suggestions
  #home.symlinks."${config.xdg.configHome}/nvim/spell/en.utf-8.add" =
  #  "${config.home.homeDirectory}/Syncthing/.config/nvim/spell/en.utf-8.add";
}
