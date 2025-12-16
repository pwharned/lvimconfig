-- ============================================================================
-- LUNARVIM CONFIGURATION
-- ============================================================================
-- Read the docs: https://www.lunarvim.org/docs/configuration
-- Example configs: https://github.com/LunarVim/starter.lvim
-- Video Tutorials: https://www.youtube.com/watch?v=sFA9kX-Ud_c&list=PLhoH5vyxr6QqGu0i7tt_XoVK9v-KvZ3m6
-- Forum: https://www.reddit.com/r/lunarvim/
-- Discord: https://discord.com/invite/Xb9B4Ny

-- ============================================================================
-- GENERAL SETTINGS
-- ============================================================================
vim.g.mapleader = " "
vim.opt.clipboard = "unnamedplus"
vim.o.background = "light"
lvim.colorscheme = "solarized"
lvim.log.level = "debug"
lvim.builtin.terminal.active = true

-- Clipboard configuration (xsel)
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

-- ============================================================================
-- DIAGNOSTIC CONFIGURATION
-- ============================================================================
vim.diagnostic.config({
  virtual_text = {
    prefix = '●',
    source = "if_many",
    spacing = 4,
    truncate = true,
  },
  float = {
    source = true,
    border = "rounded",
    header = "",
    prefix = "",
  },
})

-- ============================================================================
-- PLUGINS
-- ============================================================================
lvim.plugins = {
  {
    "scalameta/nvim-metals",
    config = function() require("user.metals").config() end,
    dependencies = {
      {
        "j-hui/fidget.nvim",
        opts = {},
      },
    }
  },
  {
  "lervag/vimtex",
  lazy = false,     -- we don't want to lazy load VimTeX
  -- tag = "v2.15", -- uncomment to pin to a specific release
  init = function()
    -- VimTeX configuration goes here, e.g.
    vim.g.vimtex_view_method = "zathura"
  end
},
  {
    "shaunsingh/solarized.nvim"
  },
  {
    "Tetralux/odin.vim"
  },
  {
    "preservim/nerdtree",
    config = function()
      vim.g.NERDTreeShowHidden = 1
    end,
  },
{
  "ray-x/go.nvim",
  dependencies = {
    "ray-x/guihua.lua",
    "neovim/nvim-lspconfig",
    "nvim-treesitter/nvim-treesitter",
  },
  config = function()
    require("go").setup()
  end,
  event = { "CmdlineEnter" },
  ft = { "go", "gomod" },
}

}
-- ============================================================================
-- NERDTREE CONFIGURATION
-- ============================================================================
vim.g.NERDTreeShowHidden = 1
vim.g.NERDTreeMinimalUI = 1
vim.g.NERDTreeIgnore = { 'node_modules', '.git' }
vim.g.NERDTreeStatusline = ''

-- ============================================================================
-- NVIMTREE CONFIGURATION
-- ============================================================================
lvim.builtin.nvimtree.setup.view.side = "left"
lvim.builtin.nvimtree.setup.auto_open = true

-- ============================================================================
-- TELESCOPE CONFIGURATION
-- ============================================================================
local actions = require("telescope.actions")
require("telescope").setup {
  defaults = {
    sort_mru = true,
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

-- ============================================================================
-- TREESITTER CONFIGURATION
-- ============================================================================
lvim.builtin.treesitter.ensure_installed = { "lua", "python", "javascript", "rust", "zig", "go" }
lvim.builtin.treesitter.highlight.enabled = true

-- ============================================================================
-- LSP CONFIGURATION
-- ============================================================================

-- Ensure LSP servers are installed
lvim.lsp.installer.setup.ensure_installed = { "clangd", "gopls" }

local lspconfig = require('lspconfig')


lspconfig.gopls.setup {
  cmd = { "gopls" },
  filetypes = { "go", "gomod", "gowork", "gotmpl" },
  root_dir = lspconfig.util.root_pattern("go.work", "go.mod", ".git"),
  settings = {
    gopls = {
      analyses = {
        unusedparams = true,
      },
      staticcheck = true,
    },
  },
}


-- Clangd setup
require("lspconfig").clangd.setup {
  cmd = { "clangd", "--header-insertion=never" },
}

-- Zig LSP (zls)
lspconfig.zls.setup {
  cmd = { "zls" },
  filetypes = { "zig", "zir" },
  root_dir = lspconfig.util.root_pattern("build.zig", ".git") or vim.loop.cwd,
  single_file_support = true,
}

-- Odin LSP (ols)
lspconfig.ols.setup {
  cmd = { "ols" },
  filetypes = { "odin" },
  root_dir = lspconfig.util.root_pattern("ols.json", ".git"),
}

-- Odin filetype detection
vim.filetype.add({
  extension = {
    odin = "odin",
  },
})

-- LSP attach autocmd for keymaps
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local opts = { buffer = args.buf }
    vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
    vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
  end,
})

-- ============================================================================
-- KEYMAPS - GENERAL
-- ============================================================================
local map = vim.keymap.set

-- Terminal
lvim.keys.normal_mode["<C-t>"] = ":belowright term<CR>:startinsert<CR>"

-- NERDTree
lvim.keys.normal_mode["<C-n>"] = ":NERDTreeToggle<CR>"
lvim.keys.normal_mode["<C-f>"] = ":NERDTreeFind<CR>"

-- Quickfix navigation
lvim.keys.normal_mode["<leader>e"] = ":cnext<CR>"

-- Buffer management
map('n', '<leader>b', '<cmd>Telescope buffers<cr>', { noremap = true, silent = true })
map('n', '<leader>bd', function()
  vim.cmd('bp')
  vim.cmd('bd #')
end, { noremap = true, silent = true })

-- ============================================================================
-- KEYMAPS - LSP
-- ============================================================================
map("n", "gr", vim.lsp.buf.references)
map("n", "<leader>dh", vim.lsp.buf.hover, { noremap = true, silent = true })

-- Diagnostic float
map("n", "<leader>df", function()
  vim.diagnostic.open_float(nil, { scope = "line", border = "rounded", focusable = true })
end, { noremap = true, silent = true })

-- Custom go-to-definition with float preview
map('n', 'pd', function()
  local params = vim.lsp.util.make_position_params()
  vim.lsp.buf_request(0, 'textDocument/definition', params, function(err, result, ctx, config)
    if err or not result or vim.tbl_isempty(result) then return end
    local uri = result[1].uri or result[1].targetUri
    local range = result[1].range or result[1].targetSelectionRange or result[1]
    local bufnr = vim.uri_to_bufnr(uri)
    vim.fn.bufload(bufnr)
    local lines = vim.api.nvim_buf_get_lines(bufnr, range.start.line, range["end"].line + 1, false)
    local opts = { border = 'rounded', title = 'definition' }
    vim.lsp.util.open_floating_preview(lines, 'text', opts)
  end)
end, { silent = true })

-- Format on 'o' key
lvim.lsp.buffer_mappings.normal_mode['o'] = { vim.lsp.buf.format, "Format" }

-- ============================================================================
-- KEYMAPS - TELESCOPE
-- ============================================================================
map('n', '<leader>ff', require('telescope.builtin').find_files, { noremap = true, silent = true })
map('n', '<leader>fg', require('telescope.builtin').live_grep, { noremap = true, silent = true })
map('n', '<leader>fb', require('telescope.builtin').buffers, { noremap = true, silent = true })
map('n', '<leader>fh', require('telescope.builtin').help_tags, { noremap = true, silent = true })

-- ============================================================================
-- KEYMAPS - WHICH-KEY TERMINAL MENU
-- ============================================================================
lvim.builtin.which_key.mappings["t"] = {
  name = "+Terminal",
  f = { "<cmd>ToggleTerm<cr>", "Floating terminal" },
  v = { "<cmd>2ToggleTerm size=30 direction=vertical<cr>", "Split vertical" },
  h = { "<cmd>2ToggleTerm size=30 direction=horizontal<cr>", "Split horizontal" },
}

-- ============================================================================
-- DEV/DEBUG UTILITIES
-- ============================================================================
-- Reload custom LSP module
map('n', '<leader>rc', function()
  package.loaded['mylsp.def'] = nil
  require('mylsp.def')
  vim.notify('reloaded mylsp.def')
end)

-- ============================================================================
-- DAP UTILITIES
-- ============================================================================

map('n', '<leader>dx', function() require('dapui').close() end, { noremap = false, silent = true })

-- ============================================================================
-- Zathura UTILITIES
-- ============================================================================


-- Compile LaTeX document
local function compile_latex()
  local file = vim.fn.expand("%:p")
  
  if not file:match("%.tex$") then
    vim.notify("Not a .tex file!", vim.log.levels.WARN)
    return
  end
  
  vim.cmd("write")  -- Save first
  
  -- Compile in the file's directory (so it finds Resume.cls)
  local dir = vim.fn.expand("%:p:h")
  local tex_file = vim.fn.expand("%:t")
  
  vim.notify("Compiling LaTeX...", vim.log.levels.INFO)
  vim.fn.system("cd '" .. dir .. "' && pdflatex '" .. tex_file .. "'")
  
  vim.notify("LaTeX compiled", vim.log.levels.INFO)
end

-- Compile and open in Zathura
local function compile_and_view()
  local file = vim.fn.expand("%:p")
  
  if not file:match("%.tex$") then
    vim.notify("Not a .tex file!", vim.log.levels.WARN)
    return
  end
  
  vim.cmd("write")
  
  -- Compile in the file's directory
  local dir = vim.fn.expand("%:p:h")
  local tex_file = vim.fn.expand("%:t")
  
  vim.notify("Compiling LaTeX...", vim.log.levels.INFO)
  local result = vim.fn.system("cd '" .. dir .. "' && xelatex '" .. tex_file .. "'")
  
  -- Check if PDF was created
  local pdf = file:gsub("%.tex$", ".pdf")
  if vim.fn.filereadable(pdf) == 1 then
    vim.fn.jobstart({"zathura", pdf}, {detach = true})
    vim.notify("Compiled and opened in Zathura", vim.log.levels.INFO)
  else
    vim.notify("Compilation failed - check :messages", vim.log.levels.ERROR)
    print(result)  -- Show error output
  end
end

-- Keymaps
vim.keymap.set('n', '<leader>lc', compile_latex, { noremap = true, silent = true, desc = "Compile LaTeX" })
vim.keymap.set('n', '<A-p>', compile_and_view, { noremap = true, silent = true, desc = "Compile and view PDF" })



vim.lsp.inlay_hint.enable(false)

