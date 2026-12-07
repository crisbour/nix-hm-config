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
    lsp_fallback = "always",
    timeout_ms = 2000,
  }
end, opts)

vim.keymap.set('v', '<C-f>', function()
  require("conform").format {
    --lsp_fallback = "always",
    timeout_ms = 1000,
    desc = "Format selected range",
  }
end, opts)
