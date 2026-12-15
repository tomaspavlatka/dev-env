-- Format on save
return {
  -- https://github.com/stevearc/conform.nvim
  "stevearc/conform.nvim",
  event = "BufWritePre",
  cmd = "ConformInfo",
  opts = {
    formatters_by_ft = {
      javascript = { "prettier" },
      javascriptreact = { "prettier" },
      typescript = { "prettier" },
      typescriptreact = { "prettier" },
      json = { "prettier" },
      python = { "ruff_format" },
    },
    formatters = {
      -- Only in projects with a prettier config, so repos that do not use
      -- prettier are never reformatted.
      prettier = { require_cwd = true },
      -- Same for ruff: only below a pyproject.toml or ruff.toml.
      ruff_format = { require_cwd = true },
    },
    format_on_save = { timeout_ms = 2000, lsp_format = "never" },
  },
}
