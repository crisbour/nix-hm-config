{ pkgs, ... }: {
  home.packages = with pkgs; [
    prettier
  ];
  programs.neovim.plugins = [{
    type = "lua";
    plugin = pkgs.vimPlugins.conform-nvim;
    # FIXME: Nix only replaces path with derivations build path when it's inlined, not for string read from file
    #config = builtins.readFile ./config/conform-nvim.lua;
    # WARN: Markdown range formatting issue: https://github.com/stevearc/conform.nvim/issues/203
    config = ''
      require("conform").setup({
        formatters_by_ft = {
          go = { "goimports" },
          json = { "jq" },
          markdown = { "prettierd", "prettier" },
          nix = { "nixfmt" },
          rust = { "rustfmt", lsp_format="fallback" },
          systemverilog = { "verible" },
          verilog = { "verible" },
          lua = { "stylua" },
        },
        formatters = {
          prettierd = { command = "${pkgs.prettierd}/bin/prettierd" },
          prettier = { command = "${pkgs.prettier}/bin/prettier" },
          goimports = { command = "${pkgs.gotools}/bin/goimports" },
          nixfmt = { command = "${pkgs.nixfmt}/bin/nixfmt" },
          verible = { command = "${pkgs.verible}/bin/verible-verilog-format" },
          rustfmt = { command = "${pkgs.rustfmt}/bin/rustfmt" },
          stylua = { command = "${pkgs.stylua}/bin/stylua" },
        },
      })

      vim.keymap.set('n', '<C-f>', function()
        require("conform").format {
          --lsp_fallback = "always",
          timeout_ms = 2000,
        }
      end, {desc="Format current buffer"})

      vim.api.nvim_create_user_command("Format", function(args)
        local range = nil
        if args.count ~= -1 then
          local end_line = vim.api.nvim_buf_get_lines(0, args.line2 - 1, args.line2, true)[1]
          range = {
            start = { args.line1, 0 },
            ["end"] = { args.line2, end_line:len() },
          }
        end
        require("conform").format({ async = true, lsp_format = "fallback", range = range })
      end, { range = true })

      vim.keymap.set('v', '<C-f>', function()
        require("conform").format {
          lsp_fallback = true,
          timeout_ms = 2000,
        }
      end, {desc = "Format selected range"})
    '';
  }];
}
