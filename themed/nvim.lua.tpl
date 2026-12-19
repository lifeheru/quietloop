-- Generated from the active quietloop theme. Do not edit directly.
vim.cmd("highlight clear")
if vim.fn.exists("syntax_on") then
  vim.cmd("syntax reset")
end

vim.o.background = "{{ mode }}"
vim.g.colors_name = "quietloop"

local c = {
  bg = "{{ background }}",
  fg = "{{ foreground }}",
  muted = "{{ muted }}",
  accent = "{{ accent }}",
  accent_fg = "{{ accent_foreground }}",
  sel_bg = "{{ selection_background }}",
  sel_fg = "{{ selection_foreground }}",
  red = "{{ color1 }}",
  green = "{{ color2 }}",
  yellow = "{{ color3 }}",
  blue = "{{ color4 }}",
  magenta = "{{ color5 }}",
  cyan = "{{ color6 }}",
  bright_red = "{{ color9 }}",
  bright_green = "{{ color10 }}",
  bright_yellow = "{{ color11 }}",
  bright_blue = "{{ color12 }}",
  bright_magenta = "{{ color13 }}",
  bright_cyan = "{{ color14 }}",
  panel = "{{ color0 }}",
  border = "{{ color8 }}",
}

local function hi(group, opts)
  vim.api.nvim_set_hl(0, group, opts)
end

hi("Normal", { fg = c.fg, bg = c.bg })
hi("NormalNC", { fg = c.fg, bg = c.bg })
hi("NormalFloat", { fg = c.fg, bg = c.panel })
hi("FloatBorder", { fg = c.accent, bg = c.panel })
hi("Cursor", { fg = c.bg, bg = c.accent })
hi("CursorLine", { bg = c.panel })
hi("CursorLineNr", { fg = c.accent, bold = true })
hi("LineNr", { fg = c.muted })
hi("SignColumn", { fg = c.muted, bg = c.bg })
hi("VertSplit", { fg = c.border, bg = c.bg })
hi("WinSeparator", { fg = c.border, bg = c.bg })
hi("StatusLine", { fg = c.fg, bg = c.panel })
hi("StatusLineNC", { fg = c.muted, bg = c.panel })
hi("Visual", { fg = c.sel_fg, bg = c.sel_bg })
hi("Search", { fg = c.accent_fg, bg = c.accent })
hi("IncSearch", { fg = c.bg, bg = c.yellow })
hi("MatchParen", { fg = c.accent, bold = true, underline = true })
hi("Pmenu", { fg = c.fg, bg = c.panel })
hi("PmenuSel", { fg = c.accent_fg, bg = c.accent })
hi("PmenuSbar", { bg = c.border })
hi("PmenuThumb", { bg = c.accent })
hi("TabLine", { fg = c.muted, bg = c.panel })
hi("TabLineSel", { fg = c.fg, bg = c.bg, bold = true })
hi("TabLineFill", { bg = c.panel })
hi("Comment", { fg = c.muted, italic = true })
hi("Constant", { fg = c.magenta })
hi("String", { fg = c.green })
hi("Character", { fg = c.green })
hi("Number", { fg = c.yellow })
hi("Boolean", { fg = c.yellow })
hi("Identifier", { fg = c.fg })
hi("Function", { fg = c.blue })
hi("Statement", { fg = c.magenta })
hi("Keyword", { fg = c.magenta })
hi("Operator", { fg = c.cyan })
hi("Type", { fg = c.yellow })
hi("Structure", { fg = c.yellow })
hi("PreProc", { fg = c.cyan })
hi("Special", { fg = c.accent })
hi("Underlined", { fg = c.blue, underline = true })
hi("Error", { fg = c.red, bold = true })
hi("ErrorMsg", { fg = c.red, bold = true })
hi("WarningMsg", { fg = c.yellow, bold = true })
hi("Todo", { fg = c.accent_fg, bg = c.accent, bold = true })
hi("DiffAdd", { fg = c.green })
hi("DiffChange", { fg = c.yellow })
hi("DiffDelete", { fg = c.red })
hi("DiffText", { fg = c.blue })
hi("DiagnosticError", { fg = c.red })
hi("DiagnosticWarn", { fg = c.yellow })
hi("DiagnosticInfo", { fg = c.blue })
hi("DiagnosticHint", { fg = c.cyan })
hi("GitSignsAdd", { fg = c.green })
hi("GitSignsChange", { fg = c.yellow })
hi("GitSignsDelete", { fg = c.red })
hi("Directory", { fg = c.blue })
hi("Title", { fg = c.accent, bold = true })
hi("WildMenu", { fg = c.accent_fg, bg = c.accent })

vim.g.terminal_color_0 = c.panel
vim.g.terminal_color_1 = c.red
vim.g.terminal_color_2 = c.green
vim.g.terminal_color_3 = c.yellow
vim.g.terminal_color_4 = c.blue
vim.g.terminal_color_5 = c.magenta
vim.g.terminal_color_6 = c.cyan
vim.g.terminal_color_7 = c.fg
vim.g.terminal_color_8 = c.border
vim.g.terminal_color_9 = c.bright_red
vim.g.terminal_color_10 = c.bright_green
vim.g.terminal_color_11 = c.bright_yellow
vim.g.terminal_color_12 = c.bright_blue
vim.g.terminal_color_13 = c.bright_magenta
vim.g.terminal_color_14 = c.bright_cyan
vim.g.terminal_color_15 = c.fg
