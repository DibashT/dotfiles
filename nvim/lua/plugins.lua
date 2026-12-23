-- ============================================================
-- plugins.lua — plugin list + all plugin setup
-- ============================================================
-- Loaded by init.lua. Read top to bottom: first the package
-- list, then each plugin's setup in startup order.
-- ============================================================

local helpers = require("config").helpers

-- ============================================================
-- 1. Plugin list (Neovim 0.12 native vim.pack)
-- ============================================================
-- NOTE: removed vague.nvim (was installed but never used).
-- Run :NvimPackUpdate after this change; the lockfile prunes itself.
vim.pack.add({
  "https://github.com/ibhagwan/fzf-lua",
  {
    src = "https://github.com/nvim-treesitter/nvim-treesitter",
    branch = "main",
    build = ":TSUpdate",
  },
  "https://github.com/neovim/nvim-lspconfig",
  "https://github.com/mfussenegger/nvim-dap",
  "https://github.com/stevearc/oil.nvim",
  "https://github.com/kdheepak/lazygit.nvim",
  "https://github.com/esmuellert/codediff.nvim",
  "https://github.com/MeanderingProgrammer/render-markdown.nvim",
  "https://github.com/goolord/alpha-nvim",
  "https://github.com/nvim-tree/nvim-web-devicons",
  { src = "https://github.com/saghen/blink.cmp", version = vim.version.range("1.x") },
  "https://github.com/nvim-lualine/lualine.nvim",
  { src = "https://github.com/echasnovski/mini.ai", version = "stable" },
  { src = "https://github.com/echasnovski/mini.comment", version = "stable" },
  { src = "https://github.com/echasnovski/mini.move", version = "stable" },
  { src = "https://github.com/echasnovski/mini.surround", version = "stable" },
  { src = "https://github.com/echasnovski/mini.indentscope", version = "stable" },
  { src = "https://github.com/echasnovski/mini.pairs", version = "stable" },
  { src = "https://github.com/echasnovski/mini.bufremove", version = "stable" },
  { src = "https://github.com/echasnovski/mini.notify", version = "stable" },
  "https://github.com/rebelot/kanagawa.nvim",
})

-- ============================================================
-- 2. UI: colorscheme + file icons
-- ============================================================
require("kanagawa").setup({
  colors = {
    theme = {
      all = {
        ui = {
          bg_gutter = "none",
        },
      },
    },
  },
})
vim.cmd("colorscheme kanagawa-wave")

require("nvim-web-devicons").setup({})

-- ============================================================
-- 3. Treesitter (deferred so startup stays fast)
-- ============================================================
local function setup_treesitter()
  local treesitter = require("nvim-treesitter")
  treesitter.setup({})
  local ensure_installed = {
    "vim",
    "vimdoc",
    "query",
    "rust",
    "c",
    "cpp",
    "c_sharp",
    "go",
    "html",
    "css",
    "javascript",
    "typescript",
    "tsx",
    "vue",
    "svelte",
    "json",
    "yaml",
    "toml",
    "xml",
    "lua",
    "markdown",
    "markdown_inline",
    "python",
    "bash",
    "dockerfile",
    "make",
    "regex",
    "git_config",
    "gitcommit",
    "gitignore",
    "git_rebase",
  }

  local config = require("nvim-treesitter.config")
  local already_installed = config.get_installed()
  local parsers_to_install = vim.tbl_filter(function(parser)
    return not vim.tbl_contains(already_installed, parser)
  end, ensure_installed)

  if #parsers_to_install > 0 then
    vim.defer_fn(function()
      treesitter.install(parsers_to_install)
    end, 100)
  end

  local group = vim.api.nvim_create_augroup("TreeSitterConfig", { clear = true })
  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    callback = function(args)
      local lang = vim.treesitter.language.get_lang(args.match)
      if lang and vim.list_contains(config.get_installed(), lang) then
        vim.treesitter.start(args.buf)
      end
    end,
  })
end

vim.defer_fn(setup_treesitter, 50)

-- ============================================================
-- 4. Statusline
-- ============================================================
require("lualine").setup({
  options = {
    theme = "kanagawa",
    component_separators = "|",
    section_separators = { left = "\238\130\180", right = "\238\130\182" },
  },
})

-- ============================================================
-- 5. Markdown rendering
-- ============================================================
require("render-markdown").setup({
  render_modes = { "n", "c" },
  anti_conceal = { enabled = false },
})

-- ============================================================
-- 6. mini.* plugins
-- ============================================================
require("mini.ai").setup({})
require("mini.comment").setup({})
require("mini.move").setup({})
require("mini.surround").setup({})
require("mini.indentscope").setup({
  draw = {
    delay = 0,
    animation = function()
      return 0
    end,
  },
})
require("mini.pairs").setup({})
require("mini.bufremove").setup({})
require("mini.notify").setup({})

-- ============================================================
-- 7. Fuzzy finder (fzf-lua) + keymaps
-- ============================================================
require("fzf-lua").setup({
  fzf_colors = true,
  winopts = {
    height = 0.95,
    width = 0.90,
    preview = {
      default = "bat",
      delay = 50,
      winopts = { number = false },
    },
  },
  files = {
    formatter = "path.filename_first",
    git_icons = true,
    file_icons = true,
  },
  grep = {
    rg_opts = "--column --line-number --no-heading --color=always --smart-case --max-columns=4096 -e",
    git_icons = true,
    file_icons = true,
  },
  ui_select = {},
  keymap = {
    builtin = {
      ["<C-d>"] = "preview-page-down",
      ["<C-u>"] = "preview-page-up",
    },
  },
})

local map = vim.keymap.set
map("n", "<leader><leader>", "<cmd>FzfLua files<cr>", { desc = "Find files" })
map("n", "<leader>/", "<cmd>FzfLua live_grep<cr>", { desc = "Find live grep" })
map("n", "<leader>fr", "<cmd>FzfLua resume<cr>", { desc = "Resume last picker" })
map("n", "<leader>,", "<cmd>FzfLua buffers<cr>", { desc = "Buffers" })
map("n", "<leader>h", "<cmd>FzfLua keymaps<cr>", { desc = "Show all keymaps" })
map("n", "<leader>fc", "<cmd>FzfLua colorschemes<cr>", { desc = "Pick colorscheme" })

-- ============================================================
-- 8. Completion (blink.cmp)
-- ============================================================
require("blink.cmp").setup({
  keymap = { preset = "default" },
  appearance = {
    use_nvim_cmp_as_default = true,
    nerd_font_variant = "mono",
  },
  signature = {
    enabled = true,
    window = { border = "rounded" },
  },
  completion = {
    list = {
      selection = { preselect = true, auto_insert = true },
    },
    menu = {
      border = "rounded",
      draw = {
        treesitter = { "lsp" },
      },
    },
    documentation = {
      auto_show = true,
      auto_show_delay_ms = 200,
      window = { border = "rounded" },
    },
  },
})

-- ============================================================
-- 9. LSP servers, keymaps, and format-on-save
-- ============================================================
vim.lsp.enable({
  "ty", -- also $ uv tool install ty@latest
  "ruff", -- also $ uv tool install ruff@latest
  "lua_ls", -- also $ brew install lua-language-server
  "ts_ls",
})

map("n", "gD", vim.lsp.buf.definition, { desc = "Go to definition" })
-- Code action (gra) and rename (grn) use Neovim's built-in LSP mappings.

-- Auto-format on save (adapted from :help auto-format).
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("my.lsp", { clear = true }),
  callback = function(ev)
    local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
    if
      not client:supports_method("textDocument/willSaveWaitUntil")
      and client:supports_method("textDocument/formatting")
    then
      vim.api.nvim_create_autocmd("BufWritePre", {
        group = vim.api.nvim_create_augroup("my.lsp.fmt", { clear = false }),
        buffer = ev.buf,
        callback = function()
          vim.lsp.buf.format({ bufnr = ev.buf, id = client.id, timeout_ms = 1000 })
        end,
      })
    end
  end,
})

-- ============================================================
-- 10. Debugging (nvim-dap + debugpy) + keymaps
-- ============================================================
local dap = require("dap")

-- also $ uv tool install debugpy@latest
dap.adapters.debugpy = function(cb, config)
  if config.request == "attach" then
    cb({
      type = "server",
      port = config.connect.port,
      host = config.connect.host or "127.0.0.1",
    })
  else
    cb({
      type = "executable",
      command = "debugpy-adapter",
    })
  end
end

-- https://github.com/microsoft/debugpy/wiki/Debug-configuration-settings
dap.configurations.python = {
  {
    type = "debugpy",
    request = "launch",
    name = "Launch file",
    program = "${file}",
    justMyCode = false,
    python = helpers.venv_python,
    cwd = helpers.venv_cwd,
  },
  {
    type = "debugpy",
    request = "launch",
    name = "Pytest current file",
    module = "pytest",
    args = { "${file}", "-s" },
    justMyCode = false,
    python = helpers.venv_python,
    cwd = helpers.venv_cwd,
  },
  {
    type = "debugpy",
    request = "launch",
    name = "Pytest current file -k",
    module = "pytest",
    args = function()
      local test_name = vim.fn.input("pytest -k: ")
      return { "${file}", "-s", "-k", test_name }
    end,
    justMyCode = false,
    python = helpers.venv_python,
    cwd = helpers.venv_cwd,
  },
}

map("n", "<leader>b", dap.toggle_breakpoint, { desc = "Debug toggle breakpoint" })
map("n", "<leader>dc", dap.continue, { desc = "Debug continue" })
map("n", "<leader>dq", dap.terminate, { desc = "Debug terminate" })
-- map("n", "<leader>dr", dap.repl.open, { desc = "Debug open REPL" })
map("n", "<leader>dr", function()
  dap.repl.open({ height = 12 }, "belowright split")
end, { desc = "Debug open REPL" })

vim.api.nvim_create_autocmd("FileType", {
  pattern = "dap-repl",
  callback = function(ev)
    map("i", "<C-p>", function()
      require("dap.repl").on_up()
    end, { buffer = ev.buf, desc = "DAP REPL previous history" })
    map("i", "<C-n>", function()
      require("dap.repl").on_down()
    end, { buffer = ev.buf, desc = "DAP REPL next history" })
  end,
})

map("n", "<leader>dl", dap.run_last, { desc = "Debug run last" })
map({ "n", "v" }, "<leader>dh", require("dap.ui.widgets").hover, { desc = "Debug hover" })
map("n", "<Down>", dap.step_over, { desc = "Debug step over" })
map("n", "<Right>", dap.step_into, { desc = "Debug step into" })
map("n", "<Left>", dap.step_out, { desc = "Debug step out" })
map("n", "<Up>", dap.restart_frame, { desc = "Debug restart frame" })

-- ============================================================
-- 11. File explorer (oil)
-- ============================================================
require("oil").setup({
  delete_to_trash = true,
  columns = {
    "icon",
    "mtime",
  },
  view_options = {
    show_hidden = true,
    sort = {
      { "type", "asc" },
      { "mtime", "desc" },
    },
  },
})

-- ============================================================
-- 12. Markdown note-taking (~/git/wiki) + keymaps
-- ============================================================
local wiki = vim.fn.expand("~/git/wiki")

-- Open the most recently edited note, or the index if none exists.
map("n", "<leader>ww", function()
  local result = vim.fn.systemlist("ls -t " .. wiki .. "/*.md 2>/dev/null | head -1")
  if result and result[1] and result[1] ~= "" then
    vim.cmd("edit " .. result[1])
  else
    vim.cmd("edit " .. wiki .. "/index.md")
  end
  vim.cmd("lcd %:p:h")
end, { desc = "Open last edited wiki file" })

-- Browse notes with oil.
map("n", "<leader>wo", "<cmd>Oil " .. wiki .. "<CR>", { desc = "Browse wiki" })

-- Create a new note.
map("n", "<leader>wn", function()
  local name = vim.fn.input("Note name: ")
  if name ~= "" then
    vim.cmd("edit " .. wiki .. "/" .. name .. ".md")
    vim.cmd("lcd %:p:h")
  end
end, { desc = "New note" })

-- Push all notes to git.
map("n", "<leader>ws", function()
  vim.fn.jobstart(
    "cd " .. vim.fn.expand("~/git/wiki") .. " && git add . && git commit -m 'update' && git push",
    {
      on_exit = function(_, code)
        if code == 0 then
          vim.notify("Wiki synced", vim.log.levels.INFO)
        else
          vim.notify("Wiki sync failed", vim.log.levels.ERROR)
        end
      end,
    }
  )
end, { desc = "Sync wiki" })

-- ============================================================
-- 13. Git: lazygit, line history, and vscode-like diffs
-- ============================================================
map("n", "<leader>g", "<cmd>LazyGit<cr>", { desc = "Lazygit" })
map("n", "<leader>gb", function()
  vim.ui.open(vim.fn.systemlist("git remote get-url origin")[1])
end, { desc = "Open git remote" })
map("n", "<leader>gl", function()
  helpers.git_line_history(vim.fn.line("."), vim.fn.line("."))
end, { desc = "Git line history" })
map("v", "<leader>gl", function()
  helpers.git_line_history(vim.fn.line("v"), vim.fn.line("."))
end, { desc = "Git line history" })

-- Codediff (vscode-like diffs).
require("codediff").setup({})
map("n", "<leader>ru", "<cmd>CodeDiff<cr>", { desc = "Code diff not staged" })
map("n", "<leader>rm", "<cmd>CodeDiff main<cr>", { desc = "Code diff main" })
map("n", "<leader>rh", "<cmd>CodeDiff HEAD~1<cr>", { desc = "Code diff previous commit" })

vim.api.nvim_create_autocmd("User", {
  pattern = "CodeDiffOpen",
  callback = function()
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
      vim.wo[win].cursorline = false
    end
  end,
})

-- ============================================================
-- 14. Start screen (alpha dashboard)
-- ============================================================
local alpha = require("alpha")
local dashboard = require("alpha.themes.dashboard")

-- Header (slim NVIM logo).
dashboard.section.header.val = {
  [[ ███╗   ██╗██╗   ██╗██╗███╗   ███╗]],
  [[ ████╗  ██║██║   ██║██║████╗ ████║]],
  [[ ██╔██╗ ██║██║   ██║██║██╔████╔██║]],
  [[ ██║╚██╗██║╚██╗ ██╔╝██║██║╚██╔╝██║]],
  [[ ██║ ╚████║ ╚████╔╝ ██║██║ ╚═╝ ██║]],
  [[ ╚═╝  ╚═══╝  ╚═══╝  ╚═╝╚═╝     ╚═╝]],
}

-- Buttons.
dashboard.section.buttons.val = {
  dashboard.button("f", "󰈞  Find File", "<cmd>FzfLua files<CR>"),
  dashboard.button("n", "\239\133\155  New File", "<cmd>ene <BAR> startinsert <CR>"),
  dashboard.button("r", "󰄉  Recent Files", "<cmd>FzfLua oldfiles<CR>"),
  dashboard.button("g", "󰊢  Git (LazyGit)", "<cmd>LazyGit<CR>"),
  dashboard.button("s", "\238\152\149  Settings", "<cmd>e $MYVIMRC<CR>"),
  dashboard.button("q", "󰅚  Quit", "<cmd>qa<CR>"),
}

-- Footer (Neovim 0.12 native package manager).
-- info = false skips per-plugin Git lookups (which made startup ~190 ms slower).
local active_count = #vim.tbl_filter(function(p)
  return p.active
end, vim.pack.get(nil, { info = false }))
-- Function is evaluated when Alpha draws on VimEnter; cache the first value
-- so later redraws (resize, etc.) show the same startup time.
local footer_ms
dashboard.section.footer.val = function()
  if not footer_ms then
    footer_ms = math.floor((vim.uv.hrtime() - vim.g.start_time_ns) / 1e6)
  end
  return "⚡ Neovim loaded " .. active_count .. " packages in " .. footer_ms .. "ms"
end

-- Highlights (Kanagawa Wave).
-- Defined here (after the colorscheme) so they survive
-- a colorscheme reload and don't rely on undefined defaults.
vim.api.nvim_set_hl(0, "AlphaHeader", { fg = "#7E9CD8" }) -- crystalBlue
vim.api.nvim_set_hl(0, "AlphaButtons", { fg = "#DCD7BA" }) -- fujiWhite
vim.api.nvim_set_hl(0, "AlphaFooter", { fg = "#727169" }) -- fujiGray
dashboard.section.header.opts.hl = "AlphaHeader"
dashboard.section.buttons.opts.hl = "AlphaButtons"
dashboard.section.footer.opts.hl = "AlphaFooter"

alpha.setup(dashboard.opts)
