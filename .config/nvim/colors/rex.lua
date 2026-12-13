-- Rex's Charcoal Atelier (dark) and Glacier Mint (light) themes.
-- Neovim reloads this file when 'background' changes, so it follows Rex.
local palettes = {
  dark = {
    bg = "#161616",
    fg = "#d6d2cc",
    cursor = "#e05d3a",
    cursor_text = "#161616",
    selection = "#3a3835",
    selection_fg = "#efece7",
    -- stylua: ignore
    ansi = {
      "#222222", "#d96a4d", "#9aab84", "#cfae7a", "#8aa0b4", "#b193a8", "#8fafa8", "#b5b1ab",
      "#5f5c58", "#e8886e", "#b3c39d", "#e0c493", "#a4b9cc", "#c8adc0", "#a8c7c0", "#efece7",
    },
  },
  light = {
    bg = "#f0f9f6",
    fg = "#2f4640",
    cursor = "#2aa88a",
    cursor_text = "#f0f9f6",
    selection = "#c6ebdd",
    selection_fg = "#2f4640",
    -- stylua: ignore
    ansi = {
      "#2f4640", "#c05045", "#3d9060", "#a48224", "#3f7ab8", "#8858ab", "#26948e", "#d2e8e0",
      "#6c837c", "#d76458", "#4aa971", "#bb9830", "#5190cc", "#9e6ec1", "#32ada6", "#fbfffd",
    },
  },
}

local p = palettes[vim.o.background]

-- Mix `color` into the background; 0 is the background, 1 is the color.
local function blend(color, amount)
  local function channel(hex, i)
    return tonumber(hex:sub(i, i + 1), 16)
  end
  local function mix(i)
    return math.floor(channel(color, i) * amount + channel(p.bg, i) * (1 - amount) + 0.5)
  end
  return ("#%02x%02x%02x"):format(mix(2), mix(4), mix(6))
end

local red, green, yellow = p.ansi[2], p.ansi[3], p.ansi[4]
local blue, magenta, cyan = p.ansi[5], p.ansi[6], p.ansi[7]
local muted = blend(p.fg, 0.75)
local comment = blend(p.fg, 0.58)
local faint = blend(p.fg, 0.35)
local border = blend(p.fg, 0.25)
local raised = blend(p.fg, 0.09)
local line = blend(p.fg, 0.05)

vim.cmd.highlight("clear")
vim.g.colors_name = "rex"

for i, color in ipairs(p.ansi) do
  vim.g["terminal_color_" .. (i - 1)] = color
end

local groups = {
  -- Editor
  Normal = { fg = p.fg, bg = p.bg },
  NormalFloat = { fg = p.fg, bg = p.bg },
  FloatBorder = { fg = border, bg = p.bg },
  FloatTitle = { fg = p.cursor, bg = p.bg, bold = true },
  Cursor = { fg = p.cursor_text, bg = p.cursor },
  TermCursor = { link = "Cursor" },
  CursorLine = { bg = line },
  CursorColumn = { bg = line },
  ColorColumn = { bg = line },
  LineNr = { fg = faint },
  CursorLineNr = { fg = p.cursor, bold = true },
  SignColumn = { fg = faint },
  FoldColumn = { fg = faint },
  Folded = { fg = muted, bg = raised },
  Visual = { fg = p.selection_fg, bg = p.selection },
  Search = { fg = p.fg, bg = blend(yellow, 0.35) },
  CurSearch = { fg = p.bg, bg = yellow },
  IncSearch = { link = "CurSearch" },
  Substitute = { fg = p.bg, bg = red },
  MatchParen = { fg = p.cursor, bg = raised, bold = true },
  NonText = { fg = faint },
  Whitespace = { fg = border },
  EndOfBuffer = { fg = p.bg },
  Conceal = { fg = comment },
  Directory = { fg = blue },
  Title = { fg = blue, bold = true },
  WinSeparator = { fg = border },
  StatusLine = { fg = p.fg, bg = raised },
  StatusLineNC = { fg = comment, bg = line },
  WinBar = { fg = p.fg, bold = true },
  WinBarNC = { fg = comment },
  TabLine = { fg = comment, bg = line },
  TabLineFill = { bg = line },
  TabLineSel = { fg = p.cursor, bg = p.bg, bold = true },
  Pmenu = { fg = p.fg, bg = p.bg },
  PmenuSel = { fg = p.selection_fg, bg = p.selection },
  PmenuKind = { fg = muted, bg = p.bg },
  PmenuExtra = { fg = comment, bg = p.bg },
  PmenuMatch = { fg = p.cursor, bold = true },
  PmenuMatchSel = { fg = p.cursor, bold = true },
  PmenuSbar = { bg = p.bg },
  PmenuThumb = { bg = border },
  WildMenu = { link = "PmenuSel" },
  QuickFixLine = { bg = raised, bold = true },
  ModeMsg = { fg = muted },
  MoreMsg = { fg = green },
  Question = { fg = green },
  ErrorMsg = { fg = red },
  WarningMsg = { fg = yellow },

  -- Syntax; treesitter and LSP groups link to these by default
  Comment = { fg = comment, italic = true },
  Constant = { fg = yellow },
  String = { fg = green },
  Character = { fg = green },
  Number = { fg = yellow },
  Boolean = { fg = yellow },
  Identifier = { fg = p.fg },
  Function = { fg = blue },
  Statement = { fg = magenta },
  Keyword = { fg = magenta },
  Operator = { fg = muted },
  PreProc = { fg = magenta },
  Type = { fg = cyan },
  Special = { fg = red },
  Delimiter = { fg = muted },
  Underlined = { fg = blue, underline = true },
  Error = { fg = red },
  Todo = { fg = p.bg, bg = yellow, bold = true },
  ["@variable"] = { fg = p.fg },
  ["@variable.builtin"] = { fg = red },
  ["@variable.parameter"] = { fg = p.fg },
  ["@variable.member"] = { fg = muted },
  ["@property"] = { fg = muted },
  ["@property.css"] = { fg = blue },
  ["@constructor"] = { fg = cyan },
  ["@tag"] = { fg = red },
  ["@tag.builtin"] = { fg = red },
  ["@tag.attribute"] = { fg = yellow },
  ["@tag.delimiter"] = { fg = comment },
  ["@markup.heading"] = { link = "Title" },
  ["@markup.link"] = { fg = blue },
  ["@markup.link.url"] = { link = "Underlined" },
  ["@markup.raw"] = { fg = green },
  ["@markup.quote"] = { fg = comment, italic = true },

  -- Diffs
  Added = { fg = green },
  Changed = { fg = yellow },
  Removed = { fg = red },
  DiffAdd = { bg = blend(green, 0.18) },
  DiffChange = { bg = blend(blue, 0.14) },
  DiffDelete = { fg = red, bg = blend(red, 0.18) },
  DiffText = { bg = blend(blue, 0.35) },

  -- Plugins
  TreesitterContext = { bg = raised },
  TreesitterContextLineNumber = { fg = comment, bg = raised },
  BlinkCmpMenuBorder = { link = "FloatBorder" },
  BlinkCmpDocBorder = { link = "FloatBorder" },
  BlinkCmpSignatureHelpBorder = { link = "FloatBorder" },
  BlinkCmpDocSeparator = { link = "FloatBorder" },
  BlinkCmpLabelMatch = { link = "PmenuMatch" },
  MiniPickMatchCurrent = { link = "PmenuSel" },
  MiniPickMatchRanges = { link = "PmenuMatch" },
  MiniPickPrompt = { fg = p.cursor, bg = p.bg },
}

for name, color in pairs({ Error = red, Warn = yellow, Info = blue, Hint = cyan, Ok = green }) do
  groups["Diagnostic" .. name] = { fg = color }
  groups["DiagnosticUnderline" .. name] = { sp = color, undercurl = true }
end

for name, color in pairs({ Bad = red, Cap = yellow, Rare = magenta, Local = cyan }) do
  groups["Spell" .. name] = { sp = color, undercurl = true }
end

for name, spec in pairs(groups) do
  vim.api.nvim_set_hl(0, name, spec)
end
