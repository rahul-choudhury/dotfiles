#!/usr/bin/env python3
"""Generate a Zed theme family from Rex's built-in theme tokens.

Run again after a Rex update or after changing Rex themes:
    python3 ~/.config/zed/themes/gen-rex-theme.py [dark-theme-id] [light-theme-id]
With no arguments it uses the dark/light theme Rex is currently set to.
"""
import json, re, subprocess, sys, os

THEMES = "/Applications/Rex.app/Contents/Resources/SuperUI_SuperDesignTokens.bundle/Contents/Resources/themes.json"
OUT = os.path.expanduser("~/.config/zed/themes/rex.json")


def rex_pref(key, default):
    try:
        return subprocess.run(["defaults", "read", "com.superlogical.rex", key],
                              capture_output=True, text=True, check=True).stdout.strip()
    except Exception:
        return default


def to_hex(v):
    v = v.strip()
    if v.startswith("#"):
        return v.lower()
    m = re.match(r"(?:rgb\()?\s*(\d+)\s+(\d+)\s+(\d+)\s*(?:/\s*([\d.]+))?\s*\)?$", v)
    if not m:
        raise ValueError(v)
    r, g, b = (int(x) for x in m.group(1, 2, 3))
    out = f"#{r:02x}{g:02x}{b:02x}"
    if m.group(4) is not None:
        out += f"{round(float(m.group(4)) * 255):02x}"
    return out


def alpha(hex_, a):
    return hex_[:7] + f"{round(a * 255):02x}"


def build(t):
    c = {k.removeprefix("--super-"): to_hex(v) for k, v in t["cssVariables"].items()
         if not k.startswith("--super-p-")}
    src = t["source"]
    ansi = [x.lower() for x in src["ansi"]]
    dark = t["appearance"] == "dark"
    bg, fg = src["background"].lower(), src["foreground"].lower()
    accent = c["accent"]
    red, green, yellow, blue, magenta, cyan = ansi[1:7]
    bred, bgreen, byellow, bblue, bmagenta, bcyan = ansi[9:15]

    def s(color, **kw):
        d = {"color": color}
        d.update(kw)
        return d

    syntax = {
        "attribute": s(yellow),
        "boolean": s(yellow),
        "comment": s(c["text-tertiary"], font_style="italic"),
        "comment.doc": s(c["text-secondary"], font_style="italic"),
        "constant": s(yellow),
        "constructor": s(cyan),
        "embedded": s(fg),
        "emphasis": s(accent, font_style="italic"),
        "emphasis.strong": s(accent, font_weight=700),
        "enum": s(cyan),
        "function": s(blue),
        "function.builtin": s(bblue),
        "hint": s(c["text-tertiary"]),
        "keyword": s(accent),
        "label": s(magenta),
        "link_text": s(blue),
        "link_uri": s(cyan, font_style="italic"),
        "namespace": s(cyan),
        "number": s(yellow),
        "operator": s(c["text-secondary"]),
        "predictive": s(c["text-tertiary"], font_style="italic"),
        "preproc": s(magenta),
        "primary": s(fg),
        "property": s(bblue if dark else blue),
        "punctuation": s(c["text-secondary"]),
        "punctuation.bracket": s(c["text-secondary"]),
        "punctuation.delimiter": s(c["text-secondary"]),
        "punctuation.list_marker": s(accent),
        "punctuation.special": s(magenta),
        "string": s(green),
        "string.escape": s(cyan),
        "string.regex": s(cyan),
        "string.special": s(cyan),
        "string.special.symbol": s(yellow),
        "tag": s(red),
        "text.literal": s(green),
        "title": s(accent, font_weight=700),
        "type": s(cyan),
        "type.builtin": s(cyan),
        "variable": s(fg),
        "variable.special": s(magenta),
        "variant": s(cyan),
    }

    border, border_strong = c["border"], c["border-strong"]
    sidebar, raised, pane = c["sidebar"], c["raised"], c["pane"]
    style = {
        "background.appearance": "opaque",
        "background": sidebar,
        "surface.background": sidebar,
        "elevated_surface.background": raised,
        "panel.background": sidebar,
        "panel.focused_border": accent,
        "panel.indent_guide": border,
        "panel.indent_guide_active": border_strong,
        "panel.indent_guide_hover": border_strong,
        "border": border,
        "border.variant": border,
        "border.focused": accent,
        "border.selected": accent,
        "border.transparent": "#00000000",
        "border.disabled": border,
        "element.background": c["control"],
        "element.hover": c["hover"],
        "element.active": c["selected"],
        "element.selected": c["selected"],
        "element.disabled": c["control"],
        "ghost_element.background": "#00000000",
        "ghost_element.hover": c["hover"],
        "ghost_element.active": c["selected"],
        "ghost_element.selected": c["selected"],
        "ghost_element.disabled": "#00000000",
        "drop_target.background": c["accent-dim"],
        "text": fg,
        "text.muted": c["text-secondary"],
        "text.placeholder": c["text-tertiary"],
        "text.disabled": c["text-tertiary"],
        "text.accent": accent,
        "icon": c["text-secondary"],
        "icon.muted": c["text-tertiary"],
        "icon.disabled": c["text-tertiary"],
        "icon.placeholder": c["text-tertiary"],
        "icon.accent": accent,
        "status_bar.background": sidebar,
        "title_bar.background": sidebar,
        "title_bar.inactive_background": sidebar,
        "toolbar.background": bg,
        "tab_bar.background": sidebar,
        "tab.inactive_background": sidebar,
        "tab.active_background": bg,
        "search.match_background": c["accent-dim"],
        "scrollbar.thumb.background": alpha(border_strong, 0.6),
        "scrollbar.thumb.hover_background": c["scrollbar-hover"],
        "scrollbar.thumb.border": "#00000000",
        "scrollbar.track.background": "#00000000",
        "scrollbar.track.border": "#00000000",
        "editor.foreground": fg,
        "editor.background": bg,
        "editor.gutter.background": bg,
        "editor.subheader.background": sidebar,
        "editor.active_line.background": c["control"] if not dark else alpha(fg, 0.03),
        "editor.highlighted_line.background": c["hover"],
        "editor.line_number": c["text-tertiary"],
        "editor.active_line_number": accent,
        "editor.invisible": border_strong,
        "editor.wrap_guide": border,
        "editor.active_wrap_guide": border_strong,
        "editor.indent_guide": border,
        "editor.indent_guide_active": border_strong,
        "editor.document_highlight.read_background": c["accent-dim-subtle"],
        "editor.document_highlight.write_background": c["accent-dim"],
        "editor.document_highlight.bracket_background": c["accent-dim"],
        "terminal.background": bg,
        "terminal.foreground": fg,
        "terminal.bright_foreground": ansi[15],
        "terminal.dim_foreground": c["text-secondary"],
        "terminal.ansi.background": bg,
        "link_text.hover": accent,
        "pane.focused_border": accent,
        "pane_group.border": border,
        "created": c["success"], "created.background": c["success-container"], "created.border": c["success-border"],
        "modified": c["warning"], "modified.background": c["warning-container"], "modified.border": c["warning-border"],
        "deleted": c["danger"], "deleted.background": c["danger-container"], "deleted.border": c["danger-border"],
        "conflict": c["warning"], "conflict.background": c["warning-container"], "conflict.border": c["warning-border"],
        "error": c["danger"], "error.background": c["danger-container"], "error.border": c["danger-border"],
        "warning": c["warning"], "warning.background": c["warning-container"], "warning.border": c["warning-border"],
        "info": c["info"], "info.background": c["info-container"], "info.border": c["info-border"],
        "hint": c["text-secondary"], "hint.background": c["control-on-overlay"], "hint.border": border,
        "success": c["success"], "success.background": c["success-container"], "success.border": c["success-border"],
        "predictive": c["text-tertiary"], "predictive.background": c["control"], "predictive.border": border,
        "unreachable": c["text-tertiary"], "unreachable.background": c["control"], "unreachable.border": border,
        "ignored": c["text-tertiary"], "ignored.background": c["control"], "ignored.border": border,
        "hidden": c["text-tertiary"], "hidden.background": c["control"], "hidden.border": border,
        "renamed": c["info"], "renamed.background": c["info-container"], "renamed.border": c["info-border"],
        "version_control.added": c["success"],
        "version_control.modified": c["warning"],
        "version_control.deleted": c["danger"],
        "players": [
            {"cursor": src["cursor"].lower(), "background": src["cursor"].lower(),
             "selection": alpha(src["selectionBackground"].lower(), 1.0)},
            {"cursor": blue, "background": blue, "selection": alpha(blue, 0.25)},
            {"cursor": green, "background": green, "selection": alpha(green, 0.25)},
            {"cursor": magenta, "background": magenta, "selection": alpha(magenta, 0.25)},
            {"cursor": yellow, "background": yellow, "selection": alpha(yellow, 0.25)},
            {"cursor": cyan, "background": cyan, "selection": alpha(cyan, 0.25)},
        ],
        "syntax": syntax,
    }
    names = ["black", "red", "green", "yellow", "blue", "magenta", "cyan", "white"]
    for i, n in enumerate(names):
        style[f"terminal.ansi.{n}"] = ansi[i]
        style[f"terminal.ansi.bright_{n}"] = ansi[i + 8]
        style[f"terminal.ansi.dim_{n}"] = alpha(ansi[i], 0.7)
    return {"name": f"Rex {t['name']}", "appearance": t["appearance"], "style": style}


def main():
    dark_id = sys.argv[1] if len(sys.argv) > 1 else rex_pref("Workspace.darkThemeID", "charcoal-atelier")
    light_id = sys.argv[2] if len(sys.argv) > 2 else rex_pref("Workspace.lightThemeID", "glacier-mint")
    themes = {t["id"]: t for t in json.load(open(THEMES))}
    family = {
        "$schema": "https://zed.dev/schema/themes/v0.2.0.json",
        "name": "Rex",
        "author": "generated from Rex.app",
        "themes": [build(themes[dark_id]), build(themes[light_id])],
    }
    with open(OUT, "w") as f:
        json.dump(family, f, indent=2)
    for t in family["themes"]:
        print(t["name"])


if __name__ == "__main__":
    main()
