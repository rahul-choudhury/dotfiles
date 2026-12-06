# Rex themes for Zed

`rex.json` is a Zed theme family generated from the terminal themes built into
Rex. Zed's dark and light themes then match Rex, color for color.
`gen-rex-theme.py` generates it. Don't edit `rex.json` by hand: change the
script and run it again.

## Usage

```sh
# Use the dark and light themes Rex is set to now
python3 ~/.config/zed/themes/gen-rex-theme.py

# Or name them: a dark theme ID, then a light one
python3 ~/.config/zed/themes/gen-rex-theme.py velvet-dusk alpine-milk
```

The script writes `~/.config/zed/themes/rex.json` and prints the names of the
themes it made. Zed reloads the file on its own.

Each theme is named `Rex <Theme Name>`, so after you switch to other Rex themes,
update `settings.json` to match:

```jsonc
"theme": {
  "mode": "system",
  "light": "Rex Glacier Mint",
  "dark": "Rex Charcoal Atelier"
}
```

To list the theme IDs Rex has:

```sh
python3 -c 'import json; [print(t["id"], "-", t["appearance"]) for t in json.load(open("/Applications/Rex.app/Contents/Resources/SuperUI_SuperDesignTokens.bundle/Contents/Resources/themes.json"))]'
```

Run the script again after a Rex update too, in case Rex changed its palettes.

## How it works

1. **Picks the themes.** With no arguments, the script reads `Workspace.darkThemeID`
   and `Workspace.lightThemeID` from Rex's preferences
   (`defaults read com.superlogical.rex`).
2. **Reads Rex's tokens** from the `themes.json` file inside Rex.app:
   `SuperUI_SuperDesignTokens.bundle/Contents/Resources/themes.json`.
   For each theme it uses:
   - `source`: the background, foreground, cursor, selection and 16 ANSI colors.
   - `cssVariables`: Rex's interface tokens (`--super-bg`, `--super-accent`,
     `--super-border` and so on) as sRGB. Zed expects sRGB, so the script uses these
     and not the Display P3 `semantic` values.
3. **Maps them onto Zed's theme keys:**

   | Rex token | Zed |
   | --- | --- |
   | `background` | editor and terminal background, active tab |
   | `sidebar` | panels, tab bar, title bar, status bar |
   | `raised` | popovers and menus (`elevated_surface`) |
   | `border`, `border-strong` | borders, indent guides, wrap guides |
   | `text`, `text-secondary`, `text-tertiary` | text, muted text, placeholders, line numbers |
   | `accent` | focus borders, active line number, accent text |
   | `hover`, `selected`, `control` | element hover, selected and resting states |
   | `success`, `warning`, `danger`, `info` | git status, diagnostics |
   | `cursor`, `selectionBackground` | the local player's cursor and selection |
   | ANSI 0–15 | Zed's terminal colors, other players' cursors |

4. **Makes the code colors.** Rex is a terminal, so it has no colors for code.
   The script builds them from the ANSI colors:

   | Syntax | Color |
   | --- | --- |
   | keywords, titles, list markers | accent |
   | functions | blue |
   | strings | green |
   | types, constructors, namespaces, escapes | cyan |
   | numbers, constants, booleans, attributes | yellow |
   | tags | red |
   | labels, preprocessor, special variables | magenta |
   | properties | bright blue in dark themes, blue in light ones |
   | operators, punctuation | secondary text |
   | comments | tertiary text, italic |

   To change these, edit the `syntax` dictionary in `build()`. To change the
   interface colors, edit the `style` dictionary.

## Requirements

- macOS, with Rex installed at `/Applications/Rex.app`
- Python 3.9 or newer, standard library only
