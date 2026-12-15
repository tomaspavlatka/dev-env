return {
  "williamboman/mason.nvim",
  dependencies = {
    "saghen/blink.cmp",
  },
  config = function()
    require("mason").setup()

    local capabilities = require("blink.cmp").get_lsp_capabilities()

    vim.lsp.config("pyright", {
      cmd = { "pyright-langserver", "--stdio" },
      filetypes = { "python" },
      capabilities = capabilities,
      settings = {
        python = {
          analysis = {
            autoSearchPaths = true,
            useLibraryCodeForTypes = true,
            diagnosticMode = "openFilesOnly",
          },
        },
      },
      -- The 0.11 way to handle environment detection dynamically
      on_init = function(client)
        local project_venv = client.root_dir .. "/.venv/bin/python"
        if vim.fn.executable(project_venv) == 1 then
          client.config.settings.python.pythonPath = project_venv
          client.notify("workspace/didChangeConfiguration", { settings = client.config.settings })
        end
      end,
    })

    -- 3. Configure TypeScript (ts_ls) using the new API
    vim.lsp.config("ts_ls", {
      cmd = { "typescript-language-server", "--stdio" },
      filetypes = { "javascript", "typescript", "typescriptreact" },
      capabilities = capabilities,
    })

    -- vscode-eslint-language-server expects the settings and handlers the VS Code
    -- extension sends; without them it fails on startup. Modelled on nvim-lspconfig's
    -- lsp/eslint.lua.
    vim.lsp.config("eslint", {
      cmd = { "vscode-eslint-language-server", "--stdio" },
      filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
      capabilities = capabilities,
      workspace_required = true,
      root_markers = {
        "eslint.config.js", "eslint.config.mjs", "eslint.config.cjs",
        "eslint.config.ts", "eslint.config.mts", "eslint.config.cts",
        ".eslintrc", ".eslintrc.js", ".eslintrc.cjs", ".eslintrc.json", ".eslintrc.yaml", ".eslintrc.yml",
      },
      settings = {
        validate = "on",
        useESLintClass = false,
        -- Must exist, but leave useFlatConfig unset: true makes the server load
        -- FlatESLint, which ESLint 10 no longer exports. ESLint 9+ is flat by default.
        experimental = {},
        codeActionOnSave = { enable = false, mode = "all" },
        format = false,
        quiet = false,
        onIgnoredFiles = "off",
        rulesCustomizations = {},
        run = "onType",
        problems = { shortenToSingleLine = false },
        nodePath = "",
        workingDirectory = { mode = "location" },
        codeAction = {
          disableRuleComment = { enable = true, location = "separateLine" },
          showDocumentation = { enable = true },
        },
      },
      before_init = function(_, config)
        local root = config.root_dir
        if not root then return end
        config.settings.workspaceFolder = { uri = root, name = vim.fn.fnamemodify(root, ":t") }
      end,
      handlers = {
        ["eslint/openDoc"] = function(_, result)
          if result then vim.ui.open(result.url) end
          return {}
        end,
        -- 4 = approved: run the project's own eslint without a prompt.
        ["eslint/confirmESLintExecution"] = function(_, result)
          if not result then return end
          return 4
        end,
        ["eslint/probeFailed"] = function()
          vim.notify("ESLint probe failed.", vim.log.levels.WARN)
          return {}
        end,
        ["eslint/noLibrary"] = function()
          vim.notify("Unable to find ESLint library.", vim.log.levels.WARN)
          return {}
        end,
      },
    })

    -- 4. Enable the servers globally
    vim.lsp.enable("pyright")
    vim.lsp.enable("ts_ls")
    vim.lsp.enable("eslint")
  end,
}
