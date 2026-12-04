-- =====================================================================
-- 1. VS CODE STYLE CORE OPTIONS & STATIC LINE NUMBERS
-- =====================================================================
vim.g.mapleader = " "              -- Set Spacebar as the Leader key
vim.opt.number = true              -- Show absolute line numbers (VS Code Style)
vim.opt.relativenumber = false     -- Kept false to completely stop the line shifting
vim.opt.mouse = "a"                -- Full mouse support (clicking, selection, scrolling)
vim.opt.clipboard = "unnamedplus"  -- Sync seamlessly with system clipboard
vim.opt.tabstop = 4                -- 4 spaces per tab
vim.opt.shiftwidth = 4             -- 4 spaces per indent step
vim.opt.expandtab = true           -- Convert tabs to actual spaces
vim.opt.termguicolors = true       -- Enable 24-bit True Colour RGB rendering
vim.opt.signcolumn = "yes"         -- Keep sidebar padding open for errors/breakpoints

-- Force OSC 52 inside tmux so Neovim clipboard syncs with your Mac
if vim.env.TMUX then
  vim.g.clipboard = {
    name = 'OSC 52',
    copy = {
      ['+'] = require('vim.ui.clipboard.osc52').copy('+'),
      ['*'] = require('vim.ui.clipboard.osc52').copy('*'),
    },
    paste = {
      ['+'] = require('vim.ui.clipboard.osc52').paste('+'),
      ['*'] = require('vim.ui.clipboard.osc52').paste('*'),
    },
  }
end

-- =====================================================================
-- 2. AUTOMATIC BOOTSTRAPPING FOR LAZY.NVIM PLUGIN MANAGER
-- =====================================================================
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com", "--branch=stable", lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)      -- Prioritise the loading sequence path

-- =====================================================================
-- 3. THE IDE CORE PLUGIN MANIFEST
-- =====================================================================
require("lazy").setup({
  -- The 2026 VS Code Dark Theme Engine
  { "D0nw0r/dark2026.nvim", name = "dark2026", priority = 1000 },

  -- Syntax Highlighting (Modern syntax parser engine)
  { "nvim-treesitter/nvim-treesitter", build = ":TSUpdate" },

  -- File Tree Explorer Sidebar
  {
    "nvim-tree/nvim-tree.lua",
    dependencies = { "nvim-tree/nvim-web-devicons" }
  },

  -- Telescope: VS Code-style Command Palette / Global File Fuzzy Finder
  {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" }
  },

  -- Native LSP (Language Server Protocol) Config Pack
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "williamboman/mason.nvim",           -- Visual App Store for downloading LSPs
      "williamboman/mason-lspconfig.nvim", -- Bridges mason installs directly into Neovim
    }
  },

  -- Modern responsive statusline to show Git Branch and status data
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" }
  }
})

-- =====================================================================
-- 4. PLUGIN INITIALIZATIONS & WORKFLOW CONFIGURATIONS
-- =====================================================================
-- Enable the VS Code Dark UI layout engine
vim.cmd.colorscheme("dark2026")

-- Treesitter Configuration Setup
require("nvim-treesitter").setup({
  ensure_installed = { "lua", "javascript", "typescript", "python", "html", "css" },
  highlight = { enable = true },
})

-- File Tree Sidebar Setup
require("nvim-tree").setup({
  view = { width = 30 },
  renderer = { icons = { show = { file = true, folder = true } } }
})

-- Telescope configuration block with Treesitter preview bypass implemented
require("telescope").setup({
  defaults = {
    preview = {
      treesitter = false, -- Safely stops the ft_to_lang tracking crash
    },
  },
})

-- Mason & Language Server Automation
require("mason").setup()

-- Configured inline handlers to align with modern mason-lspconfig updates
require("mason-lspconfig").setup({
  ensure_installed = { "ts_ls", "pyright", "lua_ls", "html", "cssls" },
  handlers = {
    function(server_name)
      require("lspconfig")[server_name].setup({})
    end,
  },
})

-- Custom Lualine Setup configuration for Git detection
require("lualine").setup({
  options = {
    theme = "auto", -- Adapts directly to your dark2026 theme colors
    icons_enabled = true,
    section_separators = "",
    component_separators = "|",
  },
  sections = {
    lualine_a = { "mode" },
    lualine_b = { "branch", "diff", "diagnostics" }, -- Displays your active branch + file changes
    lualine_c = { { "filename", path = 1 } },        -- Shows relative file path
    lualine_x = { "encoding", "filetype" },
    lualine_y = { "progress" },
    lualine_z = { "location" }
  }
})

-- =====================================================================
-- 5. UI BEAUTIFICATION (GLOBAL DIAGNOSTIC FLOATING POPUPS)
-- =====================================================================
-- Configures the real-time inline text lines and error popup windows
vim.diagnostic.config({
  virtual_text = true, -- Shows inline error warnings at the end of code rows
  float = { border = "rounded", focusable = false }, -- FIXED: Modern, ghost error windows
})

-- =====================================================================
-- 6. CODE INTROSPECTION & VS CODE EMULATION KEYBINDINGS
-- =====================================================================
local keymap = vim.keymap.set

-- Sidebar Tree Navigation
keymap("n", "<C-b>", ":NvimTreeToggle<CR>", { silent = true })

-- Telescope Fuzzy File Finders
keymap("n", "<leader>f", ":Telescope find_files<CR>", { silent = true })
keymap("n", "<leader>g", ":Telescope live_grep<CR>", { silent = true })

-- Code Introspection Tracking
keymap("n", "gd", vim.lsp.buf.definition, { silent = true })     -- Go to definition
keymap("n", "gr", vim.lsp.buf.references, { desc = "References" }) -- List usage locations
keymap("n", "gi", vim.lsp.buf.implementation, { silent = true }) -- Go to implementation

-- FIXED: Modern execution format passes styling parameters directly into the function call
-- This strips focus capabilities, meaning clicking it or moving into it does nothing.
keymap("n", "K", function()
  vim.lsp.buf.hover({ border = "rounded", focusable = false })
end, { silent = true })

-- Advanced Error Navigation
keymap("n", "[d", vim.diagnostic.goto_prev, { desc = "Prev Error" })
keymap("n", "]d", vim.diagnostic.goto_next, { desc = "Next Error" })
keymap("n", "<leader>d", vim.diagnostic.open_float, { desc = "Line Error Popup" })
keymap("n", "<leader>rn", vim.lsp.buf.rename, { silent = true }) -- Smart refactor variable rename

