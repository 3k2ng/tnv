-- set
vim.o.number = true
vim.o.relativenumber = true
vim.o.tabstop = 2
vim.o.shiftwidth = 0
vim.o.softtabstop = -1
vim.o.expandtab = true
vim.o.shiftround = true
vim.o.breakindent = true
vim.o.ignorecase = true
vim.o.cursorline = true
vim.o.signcolumn = "yes:2"
vim.diagnostic.config({ virtual_text = true })

-- map
vim.g.mapleader = " "
vim.g.maplocalleader = ","
vim.keymap.set("", " ", "<nop>")
vim.keymap.set("n", "<S-h>", "<cmd>bprevious<cr>")
vim.keymap.set("n", "<S-l>", "<cmd>bnext<cr>")
vim.keymap.set("t", "<esc>", "<C-\\><C-n>")

-- pack
local gh = function(x) return "https://github.com/" .. x end

vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if kind == "delete" then return end
    if name == "telescope-fzf-native.nvim" then
      vim.system({ "make" }, { cwd = ev.data.path })
    elseif name == "nvim-treesitter" and kind == "update" then
      if not ev.data.active then vim.cmd.packadd("nvim-treesitter") end
      vim.cmd("TSUpdate")
    end
  end,
})

vim.pack.add({
  gh("loctvl842/monokai-pro.nvim"),
  gh("nvim-tree/nvim-web-devicons"),
  gh("nvim-lualine/lualine.nvim"),
  gh("lewis6991/gitsigns.nvim"),
  gh("nvim-lua/plenary.nvim"),
  gh("nvim-telescope/telescope-fzf-native.nvim"),
  gh("nvim-telescope/telescope.nvim"),
  { src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },
  gh("neovim/nvim-lspconfig"),
  gh("folke/lazydev.nvim"),
  gh("rafamadriz/friendly-snippets"),
  { src = gh("saghen/blink.cmp"), version = vim.version.range("1") },
})

-- ui
require("monokai-pro").setup()
vim.cmd.colorscheme("monokai-pro")
require("lualine").setup()
require("gitsigns").setup()

-- telescope
local telescope = require("telescope")
telescope.setup()
pcall(telescope.load_extension, "fzf")
local tb = require("telescope.builtin")
vim.keymap.set("n", "<leader>sf", tb.find_files)
vim.keymap.set("n", "<leader>sg", tb.live_grep)
vim.keymap.set("n", "<leader>sb", tb.buffers)
vim.keymap.set("n", "<leader>sh", tb.help_tags)

-- treesitter
vim.api.nvim_create_autocmd("FileType", {
  callback = function(ev)
    local lang = vim.treesitter.language.get_lang(ev.match)
    if not lang then return end
    if pcall(vim.treesitter.start, ev.buf, lang) then
      vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    elseif vim.list_contains(require("nvim-treesitter").get_available(), lang) then
      require("nvim-treesitter").install(lang) -- highlighting kicks in after :e
    end
  end,
})

-- completion
require("lazydev").setup()
require("blink.cmp").setup({
  keymap = {
    preset = "enter",
    ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
    ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
  },
  completion = { documentation = { auto_show = true } },
  signature = { enabled = true },
  sources = {
    default = { "lazydev", "lsp", "path", "snippets", "buffer" },
    providers = {
      lazydev = { name = "LazyDev", module = "lazydev.integrations.blink", score_offset = 100 },
    },
  },
})

-- lsp
vim.lsp.config("clangd", {
  cmd = {
    "clangd", "--background-index", "--clang-tidy", "--header-insertion=never",
    "--completion-style=detailed", "--function-arg-placeholders=0", "--fallback-style=llvm",
  },
})
vim.lsp.enable({ "lua_ls", "clangd" })

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local map = function(mode, lhs, rhs) vim.keymap.set(mode, lhs, rhs, { buffer = ev.buf }) end
    map("n", "gd", tb.lsp_definitions)
    map("n", "gr", tb.lsp_references)
    map("n", "gI", tb.lsp_implementations)
    map("n", "gD", vim.lsp.buf.declaration)
    map("n", "<leader>D", tb.lsp_type_definitions)
    map("n", "<leader>ds", tb.lsp_document_symbols)
    map("n", "<leader>ws", tb.lsp_dynamic_workspace_symbols)
    map("n", "<leader>rn", vim.lsp.buf.rename)
    map({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action)
    map("", "<leader>cf", function() vim.lsp.buf.format({ async = true }) end)
  end,
})
