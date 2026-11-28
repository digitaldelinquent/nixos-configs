return {
    "nvim-mini/mini.pick",
    version = "*",
    config = function()
        local pick = require("mini.pick")
        pick.setup()

        vim.keymap.set("n", "<leader>f", pick.builtin.files, { desc = "Mini pick find files" })
    end
}
