-- Neovim config: a project file browser and search.
-- Press Space and wait: which-key shows the shortcuts.
--
--   Space e    show or hide the file browser
--   Space o    show the current file in the file browser
--   Space f    find a file by name
--   Space g    search text in the project (live grep)
--   Space *    search the word under the cursor in the project
--   Space /    search lines in the current file
--   Space b    switch between open files
--   Space r    recently opened files
--   Space .    open the last search again
--
-- Code (when a language server is running for the file):
--   gd         go to definition        K          show docs for the word
--   grr        find references         grn        rename everywhere
--   gra        code actions (fixes)    [d / ]d    previous / next problem
--   Space s    symbols in the file     Space S    symbols in the project
--   Space d    problems in the file    Space D    problems in the project
--   Space F    format the file
-- Completion pops up while typing: Ctrl-n/Ctrl-p choose, Ctrl-y accept, Ctrl-e close,
-- Ctrl-Space opens it by hand.
--
-- In the file browser: Enter opens, a adds, r renames, d deletes, g? shows all keys.
-- In a search list: Ctrl-j/k move, Enter opens, Ctrl-v opens in a split, Esc closes.

-- Space is the leader key. Set it before the shortcuts that use it.
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- nvim-tree replaces the built-in file browser netrw.
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- Editor settings
local o = vim.opt
o.number = true            -- line numbers
o.mouse = "a"              -- the mouse works in all modes
o.clipboard = "unnamedplus" -- yank and paste use the macOS clipboard
o.ignorecase = true        -- search ignores case ...
o.smartcase = true         -- ... unless the search has a capital letter
o.splitright = true        -- new splits open to the right ...
o.splitbelow = true        -- ... and below
o.signcolumn = "yes"       -- no jumping text when signs appear
o.cursorline = true
o.scrolloff = 5            -- keep 5 lines visible above and below the cursor
o.undofile = true          -- undo works after closing and opening a file
o.expandtab = true         -- Tab inserts spaces
o.shiftwidth = 2
o.tabstop = 2
o.termguicolors = true

-- Esc clears the search highlight.
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<cr>")

-- The plugin manager vim.pack needs Neovim 0.12. An older Neovim (for example from apt)
-- starts without plugins.
if not vim.pack then
  vim.notify("Neovim 0.12 or newer is needed for the plugins.", vim.log.levels.WARN)
  return
end

-- Plugins. Neovim downloads them on the first start into ~/.local/share/nvim/site/pack/core.
-- :lua vim.pack.update() updates them.
vim.pack.add({
  "https://github.com/nvim-tree/nvim-tree.lua",
  "https://github.com/ibhagwan/fzf-lua",
  "https://github.com/folke/which-key.nvim",
  "https://github.com/neovim/nvim-lspconfig", -- ready-made settings for language servers
}, { confirm = false })

-- File browser. Plain text symbols, so it needs no special font.
require("nvim-tree").setup({
  view = { width = 35 },
  renderer = {
    group_empty = true, -- show a/b/c as one entry if a and b have only one folder each
    icons = {
      show = { file = false, folder = true, folder_arrow = false, git = true },
      glyphs = {
        folder = { default = "+", open = "-", empty = "+", empty_open = "-",
                   symlink = "+", symlink_open = "-" },
        git = { unstaged = "M", staged = "S", unmerged = "U", renamed = "R",
                untracked = "?", deleted = "D", ignored = "!" },
      },
    },
  },
  filters = { custom = { "^.git$" } },
  update_focused_file = { enable = true }, -- follow the current file
})

-- Search. Uses fzf, and ripgrep to search text.
local fzf = require("fzf-lua")
fzf.setup({ "default", files = { hidden = true } }) -- hidden = files starting with a dot

local map = function(keys, action, desc)
  vim.keymap.set("n", keys, action, { desc = desc })
end
map("<leader>e", "<cmd>NvimTreeToggle<cr>", "File browser")
map("<leader>o", "<cmd>NvimTreeFindFile<cr>", "Show file in browser")
map("<leader>f", fzf.files, "Find file")
map("<leader>g", fzf.live_grep, "Search in project")
map("<leader>*", fzf.grep_cword, "Search word under cursor")
map("<leader>/", fzf.blines, "Search in file")
map("<leader>b", fzf.buffers, "Open files")
map("<leader>r", fzf.oldfiles, "Recent files")
map("<leader>.", fzf.resume, "Last search")

-- Shows the shortcuts after you press Space.
require("which-key").setup({ icons = { mappings = false } })

-- Code intelligence (LSP). Neovim's built-in LSP client does the work; nvim-lspconfig
-- only knows how to start each server. A server below is turned on only when it is
-- installed, so install the ones you need, for example:
--   brew install lua-language-server clojure-lsp/brew/clojure-lsp-native
--   npm install -g typescript typescript-language-server vscode-langservers-extracted
-- :checkhealth vim.lsp shows which servers are running for the current file.
local servers = {
  "lua_ls",                  -- Lua (this config)
  "ts_ls",                   -- TypeScript / JavaScript
  "clojure_lsp",             -- Clojure / ClojureScript
  "pyright",                 -- Python
  "gopls",                   -- Go
  "rust_analyzer",           -- Rust
  "jsonls", "cssls", "html", -- JSON, CSS, HTML (vscode-langservers-extracted)
  "bashls",                  -- shell scripts
}

-- Teach lua_ls about Neovim's own Lua API, so `vim.` is not flagged in this file.
vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" },
      workspace = { library = { vim.env.VIMRUNTIME }, checkThirdParty = false },
    },
  },
})

-- Neovim opens .edn files as filetype "clojure"; lspconfig's extra "edn" entry only
-- triggers an "Unknown filetype" warning in :checkhealth.
vim.lsp.config("clojure_lsp", { filetypes = { "clojure" } })

for _, name in ipairs(servers) do
  local cmd = (vim.lsp.config[name] or {}).cmd
  if type(cmd) == "function" or (type(cmd) == "table" and vim.fn.executable(cmd[1]) == 1) then
    vim.lsp.enable(name)
  end
end

-- Problems: show the message at the end of the line, worst first.
vim.diagnostic.config({
  virtual_text = true,
  severity_sort = true,
  float = { border = "rounded" },
})

-- Completion menu: always show it, don't pre-select, show docs next to it.
o.completeopt = { "menuone", "noselect", "popup" }

-- When a server starts for a file: turn on completion and the code shortcuts.
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local buf = args.buf
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client and client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, client.id, buf, { autotrigger = true })
    end

    local function bmap(mode, keys, action, desc)
      vim.keymap.set(mode, keys, action, { buffer = buf, desc = desc })
    end
    -- Built in already: K docs, grn rename, gra code action, [d ]d problems.
    bmap("n", "gd", vim.lsp.buf.definition, "Go to definition")
    bmap("n", "grr", fzf.lsp_references, "References")
    bmap("n", "<leader>s", fzf.lsp_document_symbols, "Symbols in file")
    bmap("n", "<leader>S", fzf.lsp_live_workspace_symbols, "Symbols in project")
    bmap("n", "<leader>d", fzf.diagnostics_document, "Problems in file")
    bmap("n", "<leader>D", fzf.diagnostics_workspace, "Problems in project")
    bmap("n", "<leader>F", function() vim.lsp.buf.format({ async = true }) end, "Format file")
    bmap("i", "<C-Space>", vim.lsp.completion.get, "Show completions")
  end,
})
