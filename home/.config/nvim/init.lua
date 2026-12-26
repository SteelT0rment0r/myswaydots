-- ==========================================
-- Neovim + Pywal16 (live reload)
-- ==========================================

vim.opt.termguicolors = true

-- vibrant-terminal writes this file: the wallpaper's background/foreground
-- with a fixed neon set for the chromatic slots. ~/.cache/wal/colors.json
-- deliberately stays wallpaper-derived (browser, waybar, rofi, btop read it).
local wal_file = vim.fn.expand("~/.cache/wal/colors-nvim.json")

-- Palette used when colors-nvim.json is missing or a slot is malformed, so
-- the editor always renders with distinguishable colors instead of falling
-- back to the default scheme. Mirrors ~/.config/sway/scripts/vibrant-terminal.
local FALLBACK = {
    color0 = "#0A0E1F", color1 = "#FF4747", color2 = "#47FF94",
    color3 = "#FFE047", color4 = "#4794FF", color5 = "#FF47FF",
    color6 = "#47F0FF", color7 = "#E6E6E6", color8 = "#8B949E",
    color9 = "#FF7A7A", color10 = "#7AFFB2", color11 = "#FFE97A",
    color12 = "#7AB2FF", color13 = "#FF7AFF", color14 = "#7AF4FF",
    color15 = "#E6E6E6",
}

local function read_wal()
    local fh = io.open(wal_file, "r")
    if not fh then
        return nil
    end
    local data = fh:read("*a")
    fh:close()
    local ok, decoded = pcall(vim.json.decode, data)
    if ok and type(decoded) == "table" then
        return decoded
    end
    return nil
end

local function apply_pywal()
    local wal = read_wal()
    local raw = (wal and type(wal.colors) == "table") and wal.colors or {}

    -- Only accept well-formed #RRGGBB values; anything else keeps the
    -- fallback so one bad entry cannot blank out a whole category.
    local c = {}
    for name, fallback in pairs(FALLBACK) do
        local value = raw[name]
        c[name] = (type(value) == "string" and value:match("^#%x%x%x%x%x%x$"))
            and value
            or fallback
    end

    local bg = (wal and wal.background) or c.color0
    local fg = (wal and wal.foreground) or c.color15
    if not (type(bg) == "string" and bg:match("^#%x%x%x%x%x%x$")) then
        bg = c.color0
    end
    if not (type(fg) == "string" and fg:match("^#%x%x%x%x%x%x$")) then
        fg = c.color15
    end

    -- color0 IS the background, so nothing can use it as a highlight
    -- background: every surface below is mixed up from the base colors.
    local function rgb(hex)
        return tonumber(hex:sub(2, 3), 16),
            tonumber(hex:sub(4, 5), 16),
            tonumber(hex:sub(6, 7), 16)
    end

    -- t=0 returns base, t=1 returns tint.
    local function blend(base, tint, t)
        local r0, g0, b0 = rgb(base)
        local r1, g1, b1 = rgb(tint)
        local function mix(a, b)
            return math.floor(a + (b - a) * t + 0.5)
        end
        return string.format("#%02X%02X%02X", mix(r0, r1), mix(g0, g1), mix(b0, b1))
    end

    -- A single bad group must not abort the rest of the palette.
    local function set(name, opts)
        pcall(vim.api.nvim_set_hl, 0, name, opts)
    end

    local raised = blend(bg, fg, 0.10)          -- floats, menus, folded
    local sunken = blend(bg, fg, 0.06)          -- inactive bars
    local line = blend(bg, c.color4, 0.22)      -- cursor line
    local sel = blend(bg, c.color4, 0.35)       -- visual selection
    local bar = blend(bg, c.color4, 0.30)       -- status line
    local divider = blend(bg, fg, 0.25)         -- window separators
    local faint = blend(bg, fg, 0.20)           -- tildes, padding

    -- Base text and surfaces --------------------------------------------
    set("Normal", { fg = fg, bg = bg })
    set("NormalNC", { fg = fg, bg = bg })
    set("NormalFloat", { fg = fg, bg = raised })
    set("FloatBorder", { fg = divider, bg = raised })
    set("FloatTitle", { fg = c.color4, bg = raised, bold = true })
    set("FloatFooter", { fg = c.color8, bg = raised })
    set("MsgArea", { fg = fg, bg = bg })
    set("ModeMsg", { fg = c.color2, bg = bg, bold = true })
    set("MoreMsg", { fg = c.color6, bg = bg })
    set("Question", { fg = c.color6, bg = bg })
    set("Title", { fg = c.color4, bg = bg, bold = true })
    set("Directory", { fg = c.color4 })
    set("Conceal", { fg = c.color8 })
    set("NonText", { fg = faint })
    set("EndOfBuffer", { fg = faint })
    set("Whitespace", { fg = faint })
    set("SpecialKey", { fg = c.color8 })
    set("WildMenu", { fg = bg, bg = c.color4, bold = true })
    set("ToolbarLine", { bg = raised })
    set("ToolbarButton", { fg = bg, bg = c.color4, bold = true })

    -- Cursor, line and selection ----------------------------------------
    set("Cursor", { fg = bg, bg = fg })
    set("lCursor", { fg = bg, bg = fg })
    set("CursorIM", { fg = bg, bg = fg })
    set("TermCursor", { fg = bg, bg = fg })
    set("CursorLine", { bg = line })
    set("CursorColumn", { bg = sunken })
    set("ColorColumn", { bg = blend(bg, c.color1, 0.18) })
    set("CursorLineNr", { fg = c.color3, bg = line, bold = true })
    set("LineNr", { fg = c.color8 })
    set("SignColumn", { fg = c.color8, bg = bg })
    set("FoldColumn", { fg = c.color8, bg = bg })
    set("Folded", { fg = c.color8, bg = raised, italic = true })
    set("Visual", { bg = sel })
    set("VisualNOS", { bg = sel })
    set("Search", { fg = bg, bg = c.color3, bold = true })
    set("IncSearch", { fg = bg, bg = c.color1, bold = true })
    set("CurSearch", { fg = bg, bg = c.color1, bold = true })
    set("Substitute", { fg = bg, bg = c.color1, bold = true })
    set("MatchParen", { fg = bg, bg = c.color6, bold = true })
    set("QuickFixLine", { bg = sel, bold = true })

    -- Status line, tabs and window dividers ------------------------------
    set("StatusLine", { fg = fg, bg = bar, bold = true })
    set("StatusLineNC", { fg = c.color8, bg = sunken })
    set("WinBar", { fg = fg, bg = bar, bold = true })
    set("WinBarNC", { fg = c.color8, bg = sunken })
    set("WinSeparator", { fg = divider, bg = bg })
    set("VertSplit", { fg = divider, bg = bg })
    set("TabLine", { fg = c.color8, bg = sunken })
    set("TabLineFill", { fg = c.color8, bg = bg })
    set("TabLineSel", { fg = bg, bg = c.color4, bold = true })
    set("MsgSeparator", { fg = divider, bg = bg })

    -- Completion menu ----------------------------------------------------
    set("Pmenu", { fg = fg, bg = raised })
    set("PmenuSel", { fg = bg, bg = c.color4, bold = true })
    set("PmenuSbar", { bg = raised })
    set("PmenuThumb", { bg = c.color8 })
    set("PmenuExtra", { fg = c.color8 })
    set("PmenuKind", { fg = c.color6 })
    set("PmenuExtraSel", { fg = bg, bg = c.color4 })
    set("PmenuKindSel", { fg = bg, bg = c.color4 })

    -- Diagnostics: one hue per severity, readable on a tinted backing -----
    local severities = {
        Error = c.color1,
        Warn = c.color3,
        Info = c.color4,
        Hint = c.color6,
        Ok = c.color2,
    }
    for name, color in pairs(severities) do
        set("Diagnostic" .. name, { fg = color })
        set("DiagnosticSign" .. name, { fg = color })
        set("DiagnosticFloating" .. name, { fg = color })
        set("DiagnosticVirtualText" .. name, { fg = color, bg = blend(bg, color, 0.15) })
        set("DiagnosticUnderline" .. name, { sp = color, undercurl = true })
    end

    -- Diff ---------------------------------------------------------------
    set("DiffAdd", { fg = c.color2, bg = blend(bg, c.color2, 0.18) })
    set("DiffChange", { fg = c.color4, bg = blend(bg, c.color4, 0.18) })
    set("DiffDelete", { fg = c.color1, bg = blend(bg, c.color1, 0.18) })
    set("DiffText", { fg = fg, bg = blend(bg, c.color4, 0.30), bold = true })

    -- Spelling -----------------------------------------------------------
    set("SpellBad", { sp = c.color1, undercurl = true })
    set("SpellCap", { sp = c.color4, undercurl = true })
    set("SpellLocal", { sp = c.color6, undercurl = true })
    set("SpellRare", { sp = c.color5, undercurl = true })

    -- Messages -----------------------------------------------------------
    set("ErrorMsg", { fg = c.color1, bg = bg, bold = true })
    set("WarningMsg", { fg = c.color3, bg = bg, bold = true })

    -- Syntax: one hue per category so keywords, types, functions, strings,
    -- numbers and comments can never be confused with each other.
    local syntax = {
        Comment = { fg = c.color8, italic = true },
        SpecialComment = { fg = c.color8, italic = true },
        Constant = { fg = c.color3 },
        Number = { fg = c.color3 },
        Float = { fg = c.color3 },
        Boolean = { fg = c.color3, bold = true },
        Character = { fg = c.color3 },
        String = { fg = c.color2 },
        Identifier = { fg = c.color5 },
        Function = { fg = c.color4, bold = true },
        Statement = { fg = c.color1 },
        Keyword = { fg = c.color1, bold = true },
        Conditional = { fg = c.color1, bold = true },
        Repeat = { fg = c.color1 },
        Label = { fg = c.color1 },
        Exception = { fg = c.color1, bold = true },
        Type = { fg = c.color6 },
        StorageClass = { fg = c.color6 },
        Structure = { fg = c.color6 },
        Typedef = { fg = c.color6 },
        PreProc = { fg = c.color5, bold = true },
        Include = { fg = c.color5, bold = true },
        Define = { fg = c.color5, bold = true },
        Macro = { fg = c.color5, bold = true },
        PreCondit = { fg = c.color5, bold = true },
        Special = { fg = c.color13 },
        SpecialChar = { fg = c.color13 },
        Tag = { fg = c.color13 },
        Operator = { fg = fg },
        Delimiter = { fg = c.color8 },
        Underlined = { fg = c.color4, underline = true },
        Error = { fg = c.color1, bold = true },
        Todo = { fg = c.color3, bold = true },
    }
    for name, opts in pairs(syntax) do
        set(name, opts)
    end

    -- nvim-treesitter captures. Inert until the plugin is installed, then
    -- these take over from the regex groups above with the same hues.
    local ts = {
        ["@variable"] = { fg = c.color5 },
        ["@variable.builtin"] = { fg = c.color5, bold = true, italic = true },
        ["@variable.parameter"] = { fg = c.color5 },
        ["@variable.member"] = { fg = c.color5 },
        ["@property"] = { fg = c.color5 },
        ["@field"] = { fg = c.color5 },
        ["@constant"] = { fg = c.color3 },
        ["@constant.builtin"] = { fg = c.color3, bold = true },
        ["@constant.macro"] = { fg = c.color5, bold = true },
        ["@function"] = { fg = c.color4, bold = true },
        ["@function.builtin"] = { fg = c.color2 },
        ["@function.method"] = { fg = c.color4, bold = true },
        ["@constructor"] = { fg = c.color6 },
        ["@type"] = { fg = c.color6 },
        ["@type.builtin"] = { fg = c.color6, italic = true },
        ["@type.definition"] = { fg = c.color6 },
        ["@module"] = { fg = c.color6 },
        ["@namespace"] = { fg = c.color6 },
        ["@keyword"] = { fg = c.color1, bold = true },
        ["@keyword.function"] = { fg = c.color1, bold = true },
        ["@keyword.return"] = { fg = c.color1, bold = true },
        ["@keyword.import"] = { fg = c.color5, bold = true },
        ["@keyword.operator"] = { fg = c.color1 },
        ["@keyword.conditional"] = { fg = c.color1, bold = true },
        ["@keyword.repeat"] = { fg = c.color1 },
        ["@keyword.exception"] = { fg = c.color1, bold = true },
        ["@keyword.storage"] = { fg = c.color6 },
        ["@operator"] = { fg = fg },
        ["@punctuation.delimiter"] = { fg = c.color8 },
        ["@punctuation.bracket"] = { fg = c.color8 },
        ["@punctuation.special"] = { fg = c.color5 },
        ["@string"] = { fg = c.color2 },
        ["@string.escape"] = { fg = c.color13 },
        ["@string.special"] = { fg = c.color13 },
        ["@character"] = { fg = c.color3 },
        ["@number"] = { fg = c.color3 },
        ["@boolean"] = { fg = c.color3, bold = true },
        ["@comment"] = { fg = c.color8, italic = true },
        ["@label"] = { fg = c.color13 },
        ["@attribute"] = { fg = c.color5 },
        ["@tag"] = { fg = c.color13 },
        ["@tag.attribute"] = { fg = c.color6 },
        ["@tag.delimiter"] = { fg = c.color8 },
        ["@text"] = { fg = fg },
        ["@text.title"] = { fg = c.color4, bold = true },
        ["@text.literal"] = { fg = c.color2 },
        ["@text.reference"] = { fg = c.color4 },
        ["@text.uri"] = { fg = c.color4, underline = true },
        ["@error"] = { fg = c.color1, bold = true },
        ["@todo"] = { fg = c.color3, bold = true },
        ["@diff.add"] = { fg = c.color2 },
        ["@diff.delete"] = { fg = c.color1 },
        ["@diff.delta"] = { fg = c.color4 },
    }
    for name, opts in pairs(ts) do
        set(name, opts)
    end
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
