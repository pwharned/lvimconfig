-- Read the docs: https://www.lunarvim.org/docs/configuration
-- Example configs: https://github.com/LunarVim/starter.lvim
-- Video Tutorials: https://www.youtube.com/watch?v=sFA9kX-Ud_c&list=PLhoH5vyxr6QqGu0i7tt_XoVK9v-KvZ3m6
-- Forum: https://www.reddit.com/r/lunarvim/
-- Discord: https://discord.com/invite/Xb9B4Ny
--


lvim.builtin.which_key.mappings["t"] = {
  name = "+Terminal",
  f = { "<cmd>ToggleTerm<cr>", "Floating terminal" },
  v = { "<cmd>2ToggleTerm size=30 direction=vertical<cr>", "Split vertical" },
  h = { "<cmd>2ToggleTerm size=30 direction=horizontal<cr>", "Split horizontal" },
}


vim.opt.clipboard = "unnamedplus" -- allows neovim to access the system clipboard

-- Configure diagnostic display
vim.diagnostic.config({
  virtual_text = {
    prefix = '●', -- Could be '■', '▎', 'x'
    source = "if_many",
    spacing = 4,
    truncate = true, -- This will truncate long messages
  },
  float = {
    source = true,
    border = "rounded",
    header = "",
    prefix = "",
  },
})
-- In your init.lua
vim.keymap.set('n', '<leader>b', '<cmd>Telescope buffers<cr>')


vim.g.clipboard = {
  name = 'xsel',
  copy = {
    ['+'] = 'xsel --input --clipboard',
    ['*'] = 'xsel --input --primary',
  },
  paste = {
    ['+'] = 'xsel --output --clipboard',
    ['*'] = 'xsel --output --primary',
  },
}
vim.g.mapleader = " " 

-- First, mappings to load diagnostics into quickfix list
-- Now, mappings to navigate through the quickfix list

lvim.plugins = {
  { "scalameta/nvim-metals", config = function() require("user.metals").config() end,
    dependencies = {
      {
        "j-hui/fidget.nvim",
        opts = {},
      },
    }
  },
 {
   "shaunsingh/solarized.nvim" 
},

  {
    "preservim/nerdtree",
    config = function()
      vim.g.NERDTreeShowHidden = 1
    end,
  },
}
lvim.lsp.installer.setup.ensure_installed = { "clangd" }
require("lspconfig").clangd.setup {
  cmd = { "clangd", "--header-insertion=never" },
}


-- place in your config.lua or a user keymaps module that's loaded
local map = vim.keymap.set



vim.keymap.set("n", "<leader>df", function()
  vim.diagnostic.open_float(nil, { scope = "line", border = "rounded", focusable = true })
  -- move to the most recently opened window (the float)
end, { noremap = true, silent = true })
map("n", "gr", vim.lsp.buf.references)

map("n", "<leader>dh", vim.lsp.buf.hover, { noremap = true, silent = true })


vim.o.background = "light"
lvim.colorscheme = "solarized"

vim.g.NERDTreeShowHidden = 1
vim.g.NERDTreeMinimalUI = 1
vim.g.NERDTreeIgnore = { 'node_modules', '.git' }
vim.g.NERDTreeStatusline = ''
lvim.keys.normal_mode["<C-t>"] = ":belowright term<CR>:startinsert<CR>"
lvim.keys.normal_mode["<leader>e"] = ":cnext<CR>"
lvim.keys.normal_mode["<C-n>"] = ":NERDTreeToggle<CR>"
lvim.keys.normal_mode["<C-f>"] = ":NERDTreeFind<CR>"
lvim.builtin.nvimtree.setup.view.side = "left"
lvim.builtin.nvimtree.setup.auto_open = true


local lspconfig = require('lspconfig')



lvim.log.level = "debug"
lvim.builtin.terminal.active = true
-- init.lua / plugin Lua
-- leader-bd example: <leader>bd will run :bp | bd #
vim.keymap.set('n', '<leader>bd', function()
  vim.cmd('bp')
  vim.cmd('bd #')
end, { noremap = true, silent = true })


local actions = require("telescope.actions")
require("telescope").setup{
  defaults = {
    -- show most recently used buffers first
    sort_mru = true,
    -- show all buffers (including hidden)
    show_all_buffers = true,
    mappings = {
      i = { ["<esc>"] = actions.close },
    },
  },
  pickers = {
    buffers = {
      sort_mru = true,
      previewer = false,
    }
  }
}
vim.keymap.set('n', '<leader>ff', require('telescope.builtin').find_files, { noremap=true, silent=true })
vim.keymap.set('n', '<leader>fg', require('telescope.builtin').live_grep,  { noremap=true, silent=true })
vim.keymap.set('n', '<leader>fb', require('telescope.builtin').buffers,    { noremap=true, silent=true })
vim.keymap.set('n', '<leader>fh', require('telescope.builtin').help_tags,  { noremap=true, silent=true })

-- keymap: leader b opens buffer picker
vim.api.nvim_set_keymap('n', '<leader>b', ':Telescope buffers<CR>', { noremap = true, silent = true })
lvim.lsp.buffer_mappings.normal_mode['o'] = { vim.lsp.buf.format, "Format" }
