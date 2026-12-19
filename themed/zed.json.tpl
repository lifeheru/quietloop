{
  "$schema": "https://zed.dev/schema/themes/v0.2.0.json",
  "name": "Quietloop",
  "author": "quietloop",
  "themes": [
    {
      "name": "Quietloop",
      "appearance": "{{ mode }}",
      "style": {
        "border": "{{ color8 }}",
        "border.variant": "{{ color8 }}",
        "border.focused": "{{ accent }}",
        "border.selected": "{{ accent }}",
        "border.transparent": "{{ background }}",
        "border.disabled": "{{ color8 }}",
        "elevated_surface.background": "{{ color0 }}",
        "surface.background": "{{ background }}",
        "background": "{{ background }}",
        "element.background": "{{ color0 }}",
        "element.hover": "{{ selection_background }}",
        "element.active": "{{ accent }}",
        "element.selected": "{{ selection_background }}",
        "element.disabled": "{{ color0 }}",
        "drop_target.background": "{{ accent }}",
        "ghost_element.background": "{{ background }}",
        "ghost_element.hover": "{{ color0 }}",
        "ghost_element.active": "{{ accent }}",
        "ghost_element.selected": "{{ selection_background }}",
        "ghost_element.disabled": "{{ color0 }}",
        "text": "{{ foreground }}",
        "text.muted": "{{ muted }}",
        "text.placeholder": "{{ muted }}",
        "text.disabled": "{{ muted }}",
        "text.accent": "{{ accent }}",
        "icon": "{{ foreground }}",
        "icon.muted": "{{ muted }}",
        "icon.disabled": "{{ muted }}",
        "icon.placeholder": "{{ muted }}",
        "icon.accent": "{{ accent }}",
        "status_bar.background": "{{ color0 }}",
        "title_bar.background": "{{ color0 }}",
        "title_bar.inactive_background": "{{ background }}",
        "toolbar.background": "{{ color0 }}",
        "tab_bar.background": "{{ color0 }}",
        "tab.inactive_background": "{{ background }}",
        "tab.active_background": "{{ color0 }}",
        "search.match_background": "{{ selection_background }}",
        "search.active_match_background": "{{ accent }}",
        "panel.background": "{{ color0 }}",
        "panel.focused_border": null,
        "pane.focused_border": null,
        "scrollbar.thumb.background": "{{ color8 }}",
        "scrollbar.thumb.hover_background": "{{ accent }}",
        "scrollbar.thumb.border": "{{ background }}",
        "scrollbar.track.background": "{{ background }}",
        "scrollbar.track.border": "{{ background }}",
        "editor.foreground": "{{ foreground }}",
        "editor.background": "{{ background }}",
        "editor.gutter.background": "{{ background }}",
        "editor.subheader.background": "{{ color0 }}",
        "editor.active_line.background": "{{ color0 }}",
        "editor.highlighted_line.background": "{{ color0 }}",
        "editor.line_number": "{{ muted }}",
        "editor.active_line_number": "{{ accent }}",
        "editor.hover_line_number": "{{ foreground }}",
        "editor.invisible": "{{ muted }}",
        "editor.wrap_guide": "{{ foreground }}",
        "editor.active_wrap_guide": "{{ foreground }}",
        "editor.document_highlight.read_background": "{{ accent }}",
        "editor.document_highlight.write_background": "{{ muted }}",
        "terminal.background": "{{ background }}",
        "terminal.foreground": "{{ foreground }}",
        "terminal.bright_foreground": "{{ foreground }}",
        "terminal.dim_foreground": "{{ muted }}",
        "terminal.ansi.black": "{{ color0 }}",
        "terminal.ansi.bright_black": "{{ color8 }}",
        "terminal.ansi.dim_black": "{{ color8 }}",
        "terminal.ansi.red": "{{ color1 }}",
        "terminal.ansi.bright_red": "{{ color9 }}",
        "terminal.ansi.dim_red": "{{ color1 }}",
        "terminal.ansi.green": "{{ color2 }}",
        "terminal.ansi.bright_green": "{{ color10 }}",
        "terminal.ansi.dim_green": "{{ color2 }}",
        "terminal.ansi.yellow": "{{ color3 }}",
        "terminal.ansi.bright_yellow": "{{ color11 }}",
        "terminal.ansi.dim_yellow": "{{ color3 }}",
        "terminal.ansi.blue": "{{ color4 }}",
        "terminal.ansi.bright_blue": "{{ color12 }}",
        "terminal.ansi.dim_blue": "{{ color4 }}",
        "terminal.ansi.magenta": "{{ color5 }}",
        "terminal.ansi.bright_magenta": "{{ color13 }}",
        "terminal.ansi.dim_magenta": "{{ color5 }}",
        "terminal.ansi.cyan": "{{ color6 }}",
        "terminal.ansi.bright_cyan": "{{ color14 }}",
        "terminal.ansi.dim_cyan": "{{ color6 }}",
        "terminal.ansi.white": "{{ color7 }}",
        "terminal.ansi.bright_white": "{{ color15 }}",
        "terminal.ansi.dim_white": "{{ muted }}",
        "link_text.hover": "{{ accent }}",
        "version_control.added": "{{ muted }}",
        "version_control.modified": "{{ color3 }}",
        "version_control.word_added": "{{ muted }}",
        "version_control.word_deleted": "{{ background }}",
        "version_control.deleted": "{{ color1 }}",
        "version_control.conflict_marker.ours": "{{ color2 }}",
        "version_control.conflict_marker.theirs": "{{ accent }}",
        "conflict": "{{ color3 }}",
        "conflict.background": "{{ color3 }}",
        "conflict.border": "{{ color0 }}",
        "created": "{{ color2 }}",
        "created.background": "{{ color2 }}",
        "created.border": "{{ color0 }}",
        "deleted": "{{ color1 }}",
        "deleted.background": "{{ color1 }}",
        "deleted.border": "{{ color0 }}",
        "error": "{{ color1 }}",
        "error.background": "{{ color1 }}",
        "error.border": "{{ color0 }}",
        "hidden": "{{ muted }}",
        "hidden.background": "{{ muted }}",
        "hidden.border": "{{ color0 }}",
        "hint": "{{ muted }}",
        "hint.background": "{{ muted }}",
        "hint.border": "{{ selection_background }}",
        "ignored": "{{ muted }}",
        "ignored.background": "{{ muted }}",
        "ignored.border": "{{ color8 }}",
        "info": "{{ accent }}",
        "info.background": "{{ accent }}",
        "info.border": "{{ selection_background }}",
        "modified": "{{ color3 }}",
        "modified.background": "{{ color3 }}",
        "modified.border": "{{ color0 }}",
        "predictive": "{{ muted }}",
        "predictive.background": "{{ muted }}",
        "predictive.border": "{{ color0 }}",
        "renamed": "{{ accent }}",
        "renamed.background": "{{ accent }}",
        "renamed.border": "{{ selection_background }}",
        "success": "{{ color2 }}",
        "success.background": "{{ color2 }}",
        "success.border": "{{ color0 }}",
        "unreachable": "{{ muted }}",
        "unreachable.background": "{{ muted }}",
        "unreachable.border": "{{ color8 }}",
        "warning": "{{ color3 }}",
        "warning.background": "{{ color3 }}",
        "warning.border": "{{ color0 }}",
        "players": [
          {
            "cursor": "{{ accent }}",
            "background": "{{ accent }}",
            "selection": "{{ selection_background }}"
          },
          {
            "cursor": "{{ accent }}",
            "background": "{{ accent }}",
            "selection": "{{ selection_background }}"
          },
          {
            "cursor": "{{ accent }}",
            "background": "{{ accent }}",
            "selection": "{{ selection_background }}"
          },
          {
            "cursor": "{{ accent }}",
            "background": "{{ accent }}",
            "selection": "{{ selection_background }}"
          },
          {
            "cursor": "{{ accent }}",
            "background": "{{ accent }}",
            "selection": "{{ selection_background }}"
          },
          {
            "cursor": "{{ accent }}",
            "background": "{{ accent }}",
            "selection": "{{ selection_background }}"
          },
          {
            "cursor": "{{ accent }}",
            "background": "{{ accent }}",
            "selection": "{{ selection_background }}"
          },
          {
            "cursor": "{{ accent }}",
            "background": "{{ accent }}",
            "selection": "{{ selection_background }}"
          }
        ],
        "syntax": {
          "attribute": {
            "color": "{{ accent }}",
            "font_style": null,
            "font_weight": null
          },
          "boolean": {
            "color": "{{ color3 }}",
            "font_style": null,
            "font_weight": null
          },
          "comment": {
            "color": "{{ muted }}",
            "font_style": null,
            "font_weight": null
          },
          "comment.doc": {
            "color": "{{ muted }}",
            "font_style": null,
            "font_weight": null
          },
          "constant": {
            "color": "{{ color3 }}",
            "font_style": null,
            "font_weight": null
          },
          "constructor": {
            "color": "{{ accent }}",
            "font_style": null,
            "font_weight": null
          },
          "embedded": {
            "color": "{{ foreground }}",
            "font_style": null,
            "font_weight": null
          },
          "emphasis": {
            "color": "{{ accent }}",
            "font_style": null,
            "font_weight": null
          },
          "emphasis.strong": {
            "color": "{{ color3 }}",
            "font_style": null,
            "font_weight": 700
          },
          "enum": {
            "color": "{{ color6 }}",
            "font_style": null,
            "font_weight": null
          },
          "function": {
            "color": "{{ accent }}",
            "font_style": null,
            "font_weight": null
          },
          "hint": {
            "color": "{{ muted }}",
            "font_style": null,
            "font_weight": null
          },
          "keyword": {
            "color": "{{ color5 }}",
            "font_style": null,
            "font_weight": null
          },
          "label": {
            "color": "{{ accent }}",
            "font_style": null,
            "font_weight": null
          },
          "link_text": {
            "color": "{{ accent }}",
            "font_style": "italic",
            "font_weight": null
          },
          "link_uri": {
            "color": "{{ color6 }}",
            "font_style": null,
            "font_weight": null
          },
          "namespace": {
            "color": "{{ foreground }}",
            "font_style": null,
            "font_weight": null
          },
          "number": {
            "color": "{{ color3 }}",
            "font_style": null,
            "font_weight": null
          },
          "operator": {
            "color": "{{ color6 }}",
            "font_style": null,
            "font_weight": null
          },
          "predictive": {
            "color": "{{ muted }}",
            "font_style": "italic",
            "font_weight": null
          },
          "preproc": {
            "color": "{{ color5 }}",
            "font_style": null,
            "font_weight": null
          },
          "primary": {
            "color": "{{ foreground }}",
            "font_style": null,
            "font_weight": null
          },
          "property": {
            "color": "{{ color1 }}",
            "font_style": null,
            "font_weight": null
          },
          "punctuation": {
            "color": "{{ foreground }}",
            "font_style": null,
            "font_weight": null
          },
          "punctuation.bracket": {
            "color": "{{ foreground }}",
            "font_style": null,
            "font_weight": null
          },
          "punctuation.delimiter": {
            "color": "{{ foreground }}",
            "font_style": null,
            "font_weight": null
          },
          "punctuation.list_marker": {
            "color": "{{ color1 }}",
            "font_style": null,
            "font_weight": null
          },
          "punctuation.markup": {
            "color": "{{ color1 }}",
            "font_style": null,
            "font_weight": null
          },
          "punctuation.special": {
            "color": "{{ color1 }}",
            "font_style": null,
            "font_weight": null
          },
          "selector": {
            "color": "{{ color3 }}",
            "font_style": null,
            "font_weight": null
          },
          "selector.pseudo": {
            "color": "{{ accent }}",
            "font_style": null,
            "font_weight": null
          },
          "string": {
            "color": "{{ color2 }}",
            "font_style": null,
            "font_weight": null
          },
          "string.escape": {
            "color": "{{ muted }}",
            "font_style": null,
            "font_weight": null
          },
          "string.regex": {
            "color": "{{ color3 }}",
            "font_style": null,
            "font_weight": null
          },
          "string.special": {
            "color": "{{ color3 }}",
            "font_style": null,
            "font_weight": null
          },
          "string.special.symbol": {
            "color": "{{ color3 }}",
            "font_style": null,
            "font_weight": null
          },
          "tag": {
            "color": "{{ accent }}",
            "font_style": null,
            "font_weight": null
          },
          "text.literal": {
            "color": "{{ color2 }}",
            "font_style": null,
            "font_weight": null
          },
          "title": {
            "color": "{{ color1 }}",
            "font_style": null,
            "font_weight": 400
          },
          "type": {
            "color": "{{ color6 }}",
            "font_style": null,
            "font_weight": null
          },
          "variable": {
            "color": "{{ foreground }}",
            "font_style": null,
            "font_weight": null
          },
          "variable.parameter": {
            "color": "{{ color1 }}",
            "font_style": null,
            "font_weight": null
          },
          "variable.special": {
            "color": "{{ color3 }}",
            "font_style": null,
            "font_weight": null
          },
          "variant": {
            "color": "{{ accent }}",
            "font_style": null,
            "font_weight": null
          },
          "diff.plus": {
            "color": "{{ color2 }}",
            "font_style": null,
            "font_weight": null
          },
          "diff.minus": {
            "color": "{{ color1 }}",
            "font_style": null,
            "font_weight": null
          }
        }
      }
    }
  ]
}
