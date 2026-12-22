-- ==========================================
-- Neovim + Pywal16 (live reload)
-- ==========================================

vim.opt.termguicolors = true

local wal_file = vim.fn.expand("~/.cache/wal/colors.json")

local function apply_pywal()
    local file = io.open(wal_file, "r")
    if not file then
        return
    end
    local data = file:read("*a")
    file:close()

    local ok, wal = pcall(vim.json.decode, data)
    if not (ok and wal and wal.colors) then
        return
    end

    local c = wal.colors

    -- Background / foreground
    vim.api.nvim_set_hl(0, "Normal", {
        fg = wal.foreground,
        bg = wal.background,
    })

    vim.api.nvim_set_hl(0, "NormalFloat", {
        fg = wal.foreground,
        bg = wal.background,
    })

    -- UI
    vim.api.nvim_set_hl(0, "CursorLine", {
        bg = c.color0,
    })

    vim.api.nvim_set_hl(0, "LineNr", {
        fg = c.color8,
    })

    vim.api.nvim_set_hl(0, "CursorLineNr", {
        fg = c.color3,
        bold = true,
    })

    vim.api.nvim_set_hl(0, "Visual", {
        bg = c.color4,
    })

    vim.api.nvim_set_hl(0, "Search", {
        fg = wal.background,
        bg = c.color3,
    })

    vim.api.nvim_set_hl(0, "IncSearch", {
        fg = wal.background,
        bg = c.color1,
    })

    vim.api.nvim_set_hl(0, "StatusLine", {
        fg = wal.foreground,
        bg = c.color0,
    })

    vim.api.nvim_set_hl(0, "StatusLineNC", {
        fg = c.color8,
        bg = c.color0,
    })

    vim.api.nvim_set_hl(0, "VertSplit", {
        fg = c.color8,
        bg = wal.background,
    })

    vim.api.nvim_set_hl(0, "Pmenu", {
        fg = wal.foreground,
        bg = c.color0,
    })

    vim.api.nvim_set_hl(0, "PmenuSel", {
        fg = wal.foreground,
        bg = c.color4,
    })

    -- Syntax
    vim.api.nvim_set_hl(0, "Comment", {
        fg = c.color8,
    })

    vim.api.nvim_set_hl(0, "Constant", {
        fg = c.color3,
    })

    vim.api.nvim_set_hl(0, "String", {
        fg = c.color2,
    })

    vim.api.nvim_set_hl(0, "Function", {
        fg = c.color4,
    })

    vim.api.nvim_set_hl(0, "Keyword", {
        fg = c.color1,
    })

    vim.api.nvim_set_hl(0, "Type", {
        fg = c.color6,
    })

    vim.api.nvim_set_hl(0, "Identifier", {
        fg = c.color5,
    })
end

apply_pywal()

-- Watch the isolated pywal cache and re-apply colors when a new wallpaper
-- is chosen in Sway. No restart or :source needed.
local function wal_mtime()
    local stat = vim.uv.fs_stat(wal_file)
    if not stat or not stat.mtime then
        return -1
    end
    return stat.mtime.sec * 1000000000 + (stat.mtime.nsec or 0)
end

local last_wal_mtime = wal_mtime()
local watcher = vim.uv.new_timer()
if watcher then
    watcher:start(1000, 1000, vim.schedule_wrap(function()
        local now = wal_mtime()
        if now ~= last_wal_mtime then
            last_wal_mtime = now
            apply_pywal()
        end
    end))
end

-- ==========================================
-- Basic settings
-- ==========================================

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.cursorline = true

vim.opt.expandtab = true
vim.opt.shiftwidth = 4
vim.opt.tabstop = 4
vim.opt.smartindent = true

vim.opt.signcolumn = "yes"
vim.opt.showmode = false
vim.opt.termguicolors = true
