return {
    "saghen/blink.cmp",
    dependencies = "rafamadriz/friendly-snippets",

    -- Release tags ship prebuilt binaries, so nothing has to be compiled
    version = "*",

    opts = {
        keymap = { preset = "enter" },

        completion = {
            list = {
                selection = { 
                    preselect = false, 
                    auto_insert = true 
                }
            }
        },

        appearance = {
            -- Fall back to nvim-cmp highlight groups for themes without blink.cmp support
            use_nvim_cmp_as_default = true,
            nerd_font_variant = "mono"
        },

        -- opts_extend below lets other plugin specs add sources without redefining this list
        sources = {
            default = { "lsp", "path", "snippets", "buffer" }
        }
    },
    opts_extend = { "sources.default" }
}
