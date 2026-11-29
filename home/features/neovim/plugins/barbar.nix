{ pkgs, ... }: {
  programs.neovim.plugins = with pkgs.vimPlugins; [
    nvim-web-devicons
    {
      plugin = barbar-nvim;
      config = ''
        -- Re-order to previous/next
        vim.keymap.set('n', '<A-<>', '<Cmd>BufferMovePrevious<CR>', { silent = true })
        vim.keymap.set('n', '<A->>', '<Cmd>BufferMoveNext<CR>', { silent = true })

        -- Close buffer
        vim.keymap.set('n', '<A-x>', '<Cmd>BufferClose<CR>', { silent = true })

        -- Buffer navigation
        vim.keymap.set('n', '<C-j>', '<Cmd>BufferPrevious<CR>')
        vim.keymap.set('n', '<C-k>', '<Cmd>BufferNext<CR>')
      '';
    }
  ];
}
