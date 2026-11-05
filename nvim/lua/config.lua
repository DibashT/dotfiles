-- ============================================================
-- config.lua — editor behavior (helpers, options, keymaps, autocmds)
-- ============================================================
-- Loaded by init.lua. Keymaps and autocmds are functions so they
-- can run AFTER plugins, matching the original startup order.
-- ============================================================

local M = {}

-- ============================================================
-- 1. Helpers (used by plugins.lua: dap + git)
-- ============================================================
M.helpers = {}

-- Prefer the project .venv python, fall back to system python.
function M.helpers.venv_python()
  local root = vim.fs.root(0, ".venv")
  return root and root .. "/.venv/bin/python" or "python3"
end

function M.helpers.venv_cwd()
  return vim.fs.root(0, ".venv") or vim.fn.getcwd()
end

-- Show git -L line/range history in a scratch diff buffer.
function M.helpers.git_line_history(start_line, end_line)
  start_line, end_line = math.min(start_line, end_line), math.max(start_line, end_line)
  local range = start_line .. "," .. end_line .. ":" .. vim.fn.expand("%:t")
  local command = { "git", "-C", vim.fn.expand("%:p:h"), "--no-pager", "log", "-L", range }
  local output = vim.fn.systemlist(command)
  local command_text = vim.fn.join(vim.tbl_map(vim.fn.shellescape, command), " ")

  vim.cmd("vnew")
  vim.bo.buftype = "nofile"
  vim.bo.filetype = "diff"
  vim.api.nvim_buf_set_lines(0, 0, -1, false, vim.list_extend({ command_text, "" }, output))
  vim.bo.modified = false
end

-- ============================================================
-- 2. Options
-- ============================================================
vim.o.number = true -- Show line numbers
vim.o.relativenumber = true -- Relative line numbers (easier jumping)
vim.o.scrolloff = 10 -- Keep 10 lines above/below cursor
vim.o.sidescrolloff = 10 -- Keep 10 columns left/right of cursor
vim.o.wrap = false -- Don't wrap lines
vim.o.mouse = "a" -- Enable mouse support

vim.o.shiftwidth = 2 -- Size of an indent
vim.o.tabstop = 2 -- Tab width
vim.o.smartindent = true -- Smart indentation
vim.o.expandtab = true -- Use spaces instead of tabs

vim.o.ignorecase = true -- Ignore case in search ...
vim.o.smartcase = true -- ... unless search has capital letters

vim.o.termguicolors = true -- Better colors
vim.o.signcolumn = "yes" -- Always show sign column
vim.o.completeopt = "menuone,noinsert,noselect" -- Completion options
vim.o.spelllang = "en" -- Spell check language
vim.o.confirm = true -- Raise dialog on unsaved buffer
-- vim.opt.colorcolumn = "80" -- Show column at 80 chars
vim.o.updatetime = 200
vim.o.timeoutlen = 300
vim.o.ttimeoutlen = 10
vim.o.splitright = true -- New window to the right
vim.o.splitbelow = true -- New window below
vim.o.undofile = true -- Persistent undo
vim.o.undolevels = 10000 -- Allow traversing much further back
-- vim.o.selection = "inclusive" -- Use inclusive selection
vim.o.wildmode = "longest:full,full" -- Command-line completion mode
vim.o.wildignorecase = true -- Case-insensitive tab completion in commands
-- Prevent text from jarringly shifting when opening splits/floats.
vim.o.splitkeep = "screen"
vim.o.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
vim.o.swapfile = false -- Disable swap file
vim.o.autoread = true -- Auto-reload changed files

vim.opt.grepprg = "rg --vimgrep --smart-case"
vim.opt.grepformat = "%f:%l:%c:%m"

-- Cursor shape per mode.
vim.o.guicursor = "n-v-c:block,i-ci-ve:block,r-cr:hor20,o:hor50"

-- Sync clipboard with system clipboard (SSH uses OSC52).
vim.schedule(function()
  local is_ssh = vim.env.SSH_TTY or vim.env.SSH_CONNECTION
  if is_ssh then
    vim.g.clipboard = "osc52"
    vim.opt.clipboard = ""
  else
    vim.g.clipboard = nil
    vim.opt.clipboard = "unnamedplus"
  end
end)

-- Diagnostics appearance + auto-show on jump.
vim.diagnostic.config({
  -- underline = false, -- Don't underline errors
  underline = true,
  virtual_text = false, -- Don't show inline text
  severity_sort = true, -- Show most severe first
  update_in_insert = false, -- Don't update while typing
  float = {
    source = "if_many",
    border = "rounded",
  },
  jump = {
    on_jump = function(diagnostic, bufnr)
      if not diagnostic then
        return
      end
      vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
    end,
  },
})

-- ============================================================
-- 3. Keymaps (general; plugin-specific ones live in plugins.lua)
-- ============================================================
function M.keymaps()
  local map = vim.keymap.set

  -- Copy paths to system clipboard.
  map("n", "<leader>cp", function()
    local path = vim.fn.expand("%:p")
    vim.fn.setreg("+", path)
    vim.notify("Copied: " .. path)
  end, { desc = "Copy absolute path" })

  map("n", "<leader>cr", function()
    local path = vim.fn.expand("%")
    vim.fn.setreg("+", path)
    vim.notify("Copied: " .. path)
  end, { desc = "Copy relative path" })

  -- Buffer navigation.
  map("n", "<leader>bn", "<Cmd>bnext<CR>", { desc = "Next buffer" })
  map("n", "<leader>bp", "<Cmd>bprevious<CR>", { desc = "Previous buffer" })

  -- Diagnostics.
  map("n", "<leader>q", vim.diagnostic.open_float, { desc = "Show diagnostic" })
  map("n", "[d", function()
    vim.diagnostic.jump({ count = -1 })
  end, { desc = "Go to previous diagnostic" })
  map("n", "]d", function()
    vim.diagnostic.jump({ count = 1 })
  end, { desc = "Go to next diagnostic" })
  map("n", "[e", function()
    vim.diagnostic.jump({ count = -1, severity = vim.diagnostic.severity.ERROR })
  end, { desc = "Go to previous error" })
  map("n", "]e", function()
    vim.diagnostic.jump({ count = 1, severity = vim.diagnostic.severity.ERROR })
  end, { desc = "Go to next error" })

  -- Move focus between windows.
  map("n", "<C-h>", "<C-w><C-h>", { desc = "Move focus to the left window" })
  map("n", "<C-l>", "<C-w><C-l>", { desc = "Move focus to the right window" })
  map("n", "<C-j>", "<C-w><C-j>", { desc = "Move focus to the lower window" })
  map("n", "<C-k>", "<C-w><C-k>", { desc = "Move focus to the upper window" })

  -- Emacs-like movements in command line.
  map("c", "<C-b>", "<Left>")
  map("c", "<C-f>", "<Right>")
  map("c", "<C-a>", "<Home>")
  map("c", "<C-e>", "<End>")
  map("c", "<M-b>", "<S-Left>")
  map("c", "<M-f>", "<S-Right>")

  -- Clear search highlight.
  map("n", "<leader>c", ":nohlsearch<CR>", { desc = "Clear search highlights" })

  -- Keep visual selection after indenting.
  map("v", "<", "<gv", { desc = "Indent left and reselect" })
  map("v", ">", ">gv", { desc = "Indent right and reselect" })

  -- Keep cursor in place when joining lines.
  map("n", "J", "mzJ`z", { desc = "Join line in cursor position" })

  -- Quick open of this config folder.
  map("n", "<leader>rc", "<cmd>Oil ~/.config/nvim<CR>", { desc = "Open config folder" })

  -- File explorer (oil setup in plugins.lua).
  map("n", "-", "<CMD>Oil<CR>", { desc = "Open parent directory" })
end

-- ============================================================
-- 4. Autocmds
-- ============================================================
function M.autocmds()
  local augroup = vim.api.nvim_create_augroup
  local autocmd = vim.api.nvim_create_autocmd

  -- Restore last cursor position when reopening a file.
  local last_cursor_group = augroup("LastCursorGroup", {})
  autocmd("BufReadPost", {
    group = last_cursor_group,
    callback = function()
      local mark = vim.api.nvim_buf_get_mark(0, '"')
      local lcount = vim.api.nvim_buf_line_count(0)
      if mark[1] > 0 and mark[1] <= lcount then
        pcall(vim.api.nvim_win_set_cursor, 0, mark)
      end
    end,
  })

  -- Highlight yanked text briefly.
  autocmd("TextYankPost", {
    group = augroup("highlight-yank", { clear = true }),
    callback = function()
      vim.hl.on_yank({ timeout = 300 })
    end,
  })
end

return M
