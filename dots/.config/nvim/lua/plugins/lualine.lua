return {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
        require("lualine").setup {
            options = {
                theme = "auto", -- follows the colorscheme (catppuccin-mocha)
                section_separators = "",
                component_separators = "",
                icons_enabled = true
            }
        }
    end
}
