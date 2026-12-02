return {
    "zzzYesYes/ndsh",
    dependencies = { "nvim-telescope/telescope.nvim" },
    config = function()
        require("ndsh").setup({
            markdown_highlight = "syntax",
            log = { level = "debug" },
            keys = {
                toggle = "<leader>ant",
                sessions = "<leader>ans",
                messages = "<leader>anm",
                model = "<leader>anM",
                reasoning = "<leader>ane",
                connect = "<leader>anp",
                plan_toggle = "<S-Tab>",
                new_session = false, -- create sessions with /new instead
            },
        })

        require("which-key").add({
            { "<leader>an", group = "ndsh" },
            { "<leader>ant", desc = "Toggle ndsh panel" },
            { "<leader>ans", desc = "Search ndsh sessions" },
            { "<leader>anm", desc = "Scan ndsh messages" },
            { "<leader>anM", desc = "Select ndsh model" },
            { "<leader>ane", desc = "Select reasoning effort" },
            { "<leader>anp", desc = "Connect ndsh provider" },
        })
    end,
}
