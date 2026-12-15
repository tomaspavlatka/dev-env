-- The main branch ignores opts (no ensure_installed, no highlight module) and does
-- not support lazy-loading: parsers come from install(), and highlighting must be
-- started per buffer with vim.treesitter.start().
return {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
        require("nvim-treesitter").install({
            "bash",
            "dockerfile",
            "hcl",
            "helm",
            "javascript",
            "json",
            "lua",
            "markdown",
            "python",
            "terraform",
            "tsx",
            "typescript",
            "yaml",
        })

        vim.api.nvim_create_autocmd("FileType", {
            callback = function(args)
                -- pcall: start() errors for filetypes with no installed parser.
                pcall(vim.treesitter.start, args.buf)
            end,
        })
    end,
}
