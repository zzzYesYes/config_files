local wk = require("which-key")
require("telescope.builtin")
-- Suggested Spec:
wk.add({
    { "<leader>S",  group = "Session" },
    { "<leader>SQ", "<cmd>lua require('persistence').stop()<cr>",                desc = "Quit without saving session" },
    { "<leader>Sc", "<cmd>lua require('persistence').load()<cr>",                desc = "Restore last session for current dir" },
    { "<leader>Sl", "<cmd>lua require('persistence').load({ last = true })<cr>", desc = "Restore last session" },
    { "<leader>T",  group = "Uncommon Tools" },
    { "<leader>Tl", "<cmd>Lazy<cr>",                                             desc = "Lazy Nvim" },
    { "<leader>Tm", "<cmd>Mason<cr>",                                            desc = "Mason" },
    { "<leader>b",  group = "Bottom Panel" },
    { "<leader>bd", "<cmd>TodoQuickFix<cr>",                                     desc = "Toggle todo list" },
    { "<leader>bt", "<cmd>ToggleTerm direction=horizontal<cr>",                  desc = "Toggle terminal" },
    { "<leader>c",  group = "Common Tools" },
    { "<leader>cf", ":lua vim.lsp.buf.format()<cr>",                             desc = "format current buf" },
    { "<leader>ch", "<cmd>noh<cr>",                                              desc = "Clear search highlight" },
    { "<leader>cr", function() require("config.project").cd() end,                 desc = "Go to project root" },
    { "<leader>h",  group = "Hydra" },
    { "<leader>l",  group = "Left Panel" },
    { "<leader>le", function() require("config.project").neo_tree() end,           desc = "File Explorer" },
    { "<leader>r",  group = "Right Panel" },
    { "<leader>rm", "<cmd>MinimapToggle<cr>",                                    desc = "Minimap" },
    { "<leader>rt", "<cmd>ToggleTerm direction=vertical<cr>",                    desc = "Vertical Terminal" },
    { "<leader>s",  group = "Search" },
    { "<leader>sB", function() require("config.project").file_browser() end,       desc = "Open file explorer" },
    { "<leader>sb", "<cmd>Telescope builtin.buffers<cr>",                        desc = "Search current bufferj" },
    { "<leader>sc", "<cmd>Telescope colorscheme<cr>",                            desc = "Search colorscheme" },
    { "<leader>sf", function() require("config.project").find_files() end,         desc = "Search file by name" },
    { "<leader>sg", function() require("config.project").live_grep() end,          desc = "Search with ripgrep" },
    {
        "<leader>sw",
        function()
            require("telescope.builtin").grep_string({ cwd = require("config.project").root() })
        end,
        desc = "Search word or selection",
        mode = { "n", "x" },
    },
    { "<leader>sh", "<cmd>Telescope help_tags<cr>",                              desc = "Search help tags" },
    { "<leader>t",  group = "Tab lines" },
    { "<leader>tc", "<cmd>BufferClose<cr>",                                      desc = "close tab" },
    { "<leader>tn", "<cmd>BufferNext<cr>",                                       desc = "next tab" },
    { "<leader>tp", "<cmd>BufferPrevious<cr>",                                   desc = "previous tab" },
    { "<leader>ts", "<cmd>BufferPick<cr>",                                       desc = "select tab" },
    { "<leader>q", "<cmd>q!<cr>",                                                desc = "quit" },
    { "<leader>w", "<cmd>w!<cr>",                                                desc = "write" },
    { "<leader>x", "<cmd>x!<cr>",                                                desc = "write and quit" },
})
-- Mappings
vim.keymap.set({ "n" }, "<C-h>", [[<cmd>wincmd h<cr>]])
vim.keymap.set({ "n" }, "<C-j>", [[<cmd>wincmd j<cr>]])
vim.keymap.set({ "n" }, "<C-k>", [[<cmd>wincmd k<cr>]])
vim.keymap.set({ "n" }, "<C-l>", [[<cmd>wincmd l<cr>]])

vim.keymap.set({"n"}, [[<C-\>]], [[<cmd>ToggleTerm<cr>]])

function _G.set_terminal_keymaps()
    local opts = { buffer = 0 }
    vim.keymap.set('t', '<esc>', [[<C-\><C-n>]], opts)
    vim.keymap.set('t', 'jk', [[<C-\><C-n>]], opts)
    vim.keymap.set('t', '<C-h>', [[<Cmd>wincmd h<CR>]], opts)
    vim.keymap.set('t', '<C-j>', [[<Cmd>wincmd j<CR>]], opts)
    vim.keymap.set('t', '<C-k>', [[<Cmd>wincmd k<CR>]], opts)
    vim.keymap.set('t', '<C-l>', [[<Cmd>wincmd l<CR>]], opts)
    vim.keymap.set('t', '<C-w>', [[<C-\><C-n><C-w>]], opts)
end

-- if you only want these mappings for toggle term use term://*toggleterm#* instead
vim.cmd('autocmd! TermOpen term://* lua set_terminal_keymaps()')

-- System clipboard. `clipboard=unnamedplus` (options.lua) already routes plain
-- yanks there; these make an explicit, deliberate copy available too.
vim.keymap.set({ "n", "v" }, "<leader>y", [["+y]], { desc = "Yank to system clipboard" })
vim.keymap.set({ "n" }, "<leader>Y", [["+Y]], { desc = "Yank line to system clipboard" })

