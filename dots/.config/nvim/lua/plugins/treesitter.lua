return {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    config = function()
        require("nvim-treesitter").install({
            "c",
            "bash",
            "python",
            "sql",
            "terraform",
            "elixir",
            "helm",
            "nix",
            "csv",
            "markdown",
            "json",
            "yaml",
            "javascript",
            "lua",
            "vim",
            "vimdoc",
            "html"
        })

        vim.api.nvim_create_autocmd("FileType", {
            callback = function()
                pcall(vim.treesitter.start)
            end,
        })
    end
}
