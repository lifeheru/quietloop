" Generated from the active quietloop theme. Do not edit directly.
hi clear
if exists("syntax_on")
  syntax reset
endif
set background={{ mode }}
let g:colors_name = "quietloop"

highlight Normal guifg={{ foreground }} guibg={{ background }}
highlight Comment guifg={{ muted }}
highlight Constant guifg={{ color5 }}
highlight String guifg={{ color2 }}
highlight Number guifg={{ color3 }}
highlight Boolean guifg={{ color3 }}
highlight Function guifg={{ color4 }}
highlight Statement guifg={{ color5 }}
highlight Keyword guifg={{ color5 }}
highlight Operator guifg={{ color6 }}
highlight Type guifg={{ color3 }}
highlight PreProc guifg={{ color6 }}
highlight Special guifg={{ accent }}
highlight Underlined guifg={{ color4 }} gui=underline
highlight Error guifg={{ color1 }} gui=bold
highlight Todo guifg={{ accent_foreground }} guibg={{ accent }} gui=bold
highlight Visual guifg={{ selection_foreground }} guibg={{ selection_background }}
highlight Search guifg={{ accent_foreground }} guibg={{ accent }}
highlight CursorLine guibg={{ color0 }}
highlight LineNr guifg={{ muted }}
highlight StatusLine guifg={{ foreground }} guibg={{ color0 }}
highlight StatusLineNC guifg={{ muted }} guibg={{ color0 }}
highlight Pmenu guifg={{ foreground }} guibg={{ color0 }}
highlight PmenuSel guifg={{ accent_foreground }} guibg={{ accent }}
highlight VertSplit guifg={{ color8 }} guibg={{ background }}
highlight Directory guifg={{ color4 }}
highlight Title guifg={{ accent }} gui=bold
