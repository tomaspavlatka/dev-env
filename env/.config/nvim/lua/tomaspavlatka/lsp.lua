local opts = { noremap = true, silent = true }

vim.keymap.set("n", "<leader>gd", vim.lsp.buf.definition, opts)
vim.keymap.set("n", "<leader>gD", vim.lsp.buf.declaration, opts)
vim.keymap.set("n", "<leader>gi", vim.lsp.buf.implementation, opts)
vim.keymap.set("n", "<leader>gr", vim.lsp.buf.references, opts)
vim.keymap.set("n", "K",  vim.lsp.buf.hover, opts)
vim.keymap.set("n", "<leader>sh", vim.lsp.buf.signature_help, opts)
vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)

-- No capabilities here: blink.cmp adds its own to every server via vim.lsp.config("*").

vim.lsp.config("pyright", {
  cmd = { "pyright-langserver", "--stdio" },
  filetypes = { "python" },
  root_markers = { "pyproject.toml", "setup.py", "setup.cfg", "requirements.txt", "pyrightconfig.json", ".git" },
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
    if not client.root_dir then return end
    local project_venv = client.root_dir .. "/.venv/bin/python"
    if vim.fn.executable(project_venv) == 1 then
      client.config.settings.python.pythonPath = project_venv
      client.notify("workspace/didChangeConfiguration", { settings = client.config.settings })
    end
  end,
})

local ts_root_markers = { "tsconfig.json", "jsconfig.json", "package.json", ".git" }

-- Upward, because monorepos hoist typescript above the package root.
local function project_typescript(dir)
  while dir do
    local ts = dir .. "/node_modules/typescript"
    if vim.uv.fs_stat(ts) then return ts end
    local parent = vim.fs.dirname(dir)
    dir = parent ~= dir and parent or nil
  end
end

-- typescript 7.x (the Go rewrite) ships no lib/tsserver.js, which ts_ls needs; its own
-- tsc serves LSP instead. ts_ls and tsgo each start only on their side of this check.
local function uses_typescript7(root)
  local ts = project_typescript(root)
  return ts ~= nil and vim.uv.fs_stat(ts .. "/lib/tsserver.js") == nil
end

-- Configure TypeScript (ts_ls) using the new API
vim.lsp.config("ts_ls", {
  cmd = { "typescript-language-server", "--stdio" },
  filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
  -- Without a root the server cannot find the project's node_modules/typescript.
  root_dir = function(bufnr, on_dir)
    local root = vim.fs.root(bufnr, ts_root_markers)
    if not uses_typescript7(root) then on_dir(root) end
  end,
  -- mise installs npm:typescript apart from the server, so the server cannot find it
  -- by itself. Point it there only when the project has no typescript of its own.
  before_init = function(params, config)
    if project_typescript(config.root_dir) then return end
    local ts_dir = vim.trim(vim.fn.system({ "mise", "where", "npm:typescript" }))
    if vim.v.shell_error ~= 0 then return end
    local tsserver = vim.fs.find("tsserver.js", { path = ts_dir, type = "file" })[1]
    -- params, not config.init_options: the initialize request is already built here.
    if tsserver then
      params.initializationOptions = vim.tbl_deep_extend("force", params.initializationOptions or {}, {
        tsserver = { path = tsserver },
      })
    end
  end,
})

vim.lsp.config("tsgo", {
  -- The project's own tsc, so the server matches the project's typescript version.
  cmd = function(dispatchers, config)
    local tsc = project_typescript(config.root_dir) .. "/bin/tsc"
    return vim.lsp.rpc.start({ tsc, "--lsp", "--stdio" }, dispatchers, { cwd = config.root_dir })
  end,
  filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
  root_dir = function(bufnr, on_dir)
    local root = vim.fs.root(bufnr, ts_root_markers)
    if root and uses_typescript7(root) then on_dir(root) end
  end,
})

-- vscode-eslint-language-server expects the settings and handlers the VS Code
-- extension sends; without them it fails on startup. Modelled on nvim-lspconfig's
-- lsp/eslint.lua.
vim.lsp.config("eslint", {
  cmd = { "vscode-eslint-language-server", "--stdio" },
  filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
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

-- Enable the servers globally
vim.lsp.enable("pyright")
vim.lsp.enable("ts_ls")
vim.lsp.enable("tsgo")
vim.lsp.enable("eslint")
