/* Generated from the active quietloop theme. Do not edit directly. */

@define-color theme_bg_color {{ background }};
@define-color theme_fg_color {{ foreground }};
@define-color theme_base_color {{ background }};
@define-color theme_text_color {{ foreground }};
@define-color theme_selected_bg_color {{ accent }};
@define-color theme_selected_fg_color {{ accent_foreground }};
@define-color theme_toolbar_bg_color {{ color0 }};
@define-color theme_toolbar_fg_color {{ foreground }};
@define-color insensitive_fg_color {{ muted }};
@define-color borders {{ color8 }};
@define-color theme_unfocused_bg_color {{ background }};
@define-color theme_unfocused_fg_color {{ foreground }};
@define-color accent_bg_color {{ accent }};
@define-color accent_fg_color {{ accent_foreground }};
@define-color accent_color {{ accent }};
@define-color window_bg_color {{ background }};
@define-color window_fg_color {{ foreground }};
@define-color view_bg_color {{ background }};
@define-color view_fg_color {{ foreground }};
@define-color headerbar_bg_color {{ color0 }};
@define-color headerbar_fg_color {{ foreground }};
@define-color sidebar_bg_color {{ color0 }};
@define-color sidebar_fg_color {{ foreground }};
@define-color card_bg_color {{ color0 }};
@define-color card_fg_color {{ foreground }};
@define-color popover_bg_color {{ color0 }};
@define-color popover_fg_color {{ foreground }};
@define-color dialog_bg_color {{ background }};
@define-color dialog_fg_color {{ foreground }};

window, .background, dialog, popover, popover.background, menu, menuitem {
  background-color: {{ background }};
  color: {{ foreground }};
}

headerbar, .titlebar, toolbar, .toolbar, actionbar {
  background-image: none;
  background-color: {{ color0 }};
  color: {{ foreground }};
  border-color: {{ color8 }};
  box-shadow: none;
}

treeview.view, .view, textview text, iconview, list, .sidebar, placessidebar, .navigation-sidebar {
  background-color: {{ background }};
  color: {{ foreground }};
}

treeview.view:selected, row:selected, .view:selected, iconview:selected, list row:selected {
  background-color: {{ accent }};
  color: {{ accent_foreground }};
}

entry, spinbutton, searchbar, .linked > entry, combobox button {
  background-image: none;
  background-color: {{ color0 }};
  color: {{ foreground }};
  border-color: {{ color8 }};
}

button, combobox button, togglebutton, menubutton > button {
  background-image: none;
  background-color: {{ color0 }};
  color: {{ foreground }};
  border-color: {{ color8 }};
  box-shadow: none;
}

button:hover, row:hover, treeview.view:hover {
  background-color: {{ selection_background }};
}

button:active, button:checked, row:active {
  background-color: {{ accent }};
  color: {{ accent_foreground }};
}

tooltip, tooltip.background {
  background-color: {{ color0 }};
  color: {{ foreground }};
  border: 1px solid {{ accent }};
}

scrollbar slider {
  background-color: {{ color8 }};
}

scrollbar slider:hover {
  background-color: {{ accent }};
}
