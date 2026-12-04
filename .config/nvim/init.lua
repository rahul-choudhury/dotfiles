local treesitter_languages = {
  "bash",
  "css",
  "diff",
  "dockerfile",
  "git_config",
  "git_rebase",
  "gitcommit",
  "go",
  "gomod",
  "gosum",
  "html",
  "markdown",
  "markdown_inline",
  "javascript",
  "json",
  "regex",
  "sql",
  "toml",
  "tsx",
  "typescript",
  "yaml",
}

local plugins = {
  { src = "https://github.com/rebelot/kanagawa.nvim" },
  { src = "https://github.com/nvim-treesitter/nvim-treesitter.git" },
  { src = "https://github.com/nvim-treesitter/nvim-treesitter-context.git" },
  { src = "https://github.com/neovim/nvim-lspconfig.git" },
  { src = "https://github.com/saghen/blink.cmp.git", version = vim.version.range("1") },
  { src = "https://github.com/stevearc/conform.nvim.git" },
  { src = "https://github.com/nvim-mini/mini.pick" },
  { src = "https://github.com/nvim-mini/mini.icons" },
  { src = "https://github.com/tpope/vim-fugitive.git" },
  { src = "https://github.com/sindrets/diffview.nvim" },
  { src = "https://github.com/tpope/vim-sleuth.git" },
  { src = "https://github.com/tpope/vim-vinegar.git" },
  { src = "https://github.com/windwp/nvim-ts-autotag.git" },
  { src = "https://github.com/windwp/nvim-autopairs.git" },
  { src = "https://github.com/folke/ts-comments.nvim.git" },
  { src = "https://github.com/kylechui/nvim-surround.git" },
}

local lsps = {
  gopls = {},
  vtsls = {
    settings = {
      vtsls = { autoUseWorkspaceTsdk = true },
    },
  },
  eslint = {},
  biome = {},
  tailwindcss = {
    settings = {
      tailwindCSS = {
        classFunctions = { "cva", "cx" },
      },
    },
  },
  cssls = {
    settings = {
      css = {
        lint = {
          unknownAtRules = "ignore",
        },
      },
    },
  },
  -- Completes var(--…) from every CSS file in the project, plus the
  -- @rahul-choudhury/ui tokens (node_modules is skipped unless listed).
  css_variables = {
    settings = {
      cssVariables = {
        lookupFiles = {
          "**/*.css",
          "node_modules/@rahul-choudhury/ui/dist/styles/tokens.css",
        },
      },
    },
  },
}

local formatters_by_ft = {
  lua = { "stylua" },
  go = { "gofmt" },
}

for _, filetype in ipairs({
  "css",
  "javascript",
  "typescript",
  "javascriptreact",
  "typescriptreact",
  "json",
  "jsonc",
}) do
  formatters_by_ft[filetype] = { "biome", "prettier", stop_after_first = true }
end

vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.undofile = true
vim.opt.hlsearch = false
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.signcolumn = "yes"
vim.opt.winborder = "rounded"
vim.opt.termguicolors = true

vim.keymap.set({ "n", "v" }, "<leader>y", [["+y]])
vim.keymap.set({ "n", "v" }, "<leader>Y", [["+Y]])
vim.keymap.set("n", "]q", "<cmd>cnext<cr>", { desc = "Next quickfix item" })
vim.keymap.set("n", "[q", "<cmd>cprev<cr>", { desc = "Previous quickfix item" })
vim.keymap.set("n", "<leader>q", "<cmd>cclose<cr>", { desc = "Close quickfix list" })

vim.api.nvim_create_autocmd("TextYankPost", {
  group = vim.api.nvim_create_augroup("highlight-yank", { clear = true }),
  callback = function()
    vim.hl.on_yank()
  end,
})

vim.api.nvim_create_autocmd("PackChanged", {
  group = vim.api.nvim_create_augroup("pack-hooks", { clear = true }),
  callback = function(event)
    local data = event.data
    if data.spec.name == "nvim-treesitter" and (data.kind == "install" or data.kind == "update") then
      if not data.active then
        vim.cmd.packadd("nvim-treesitter")
      end
      vim.cmd("TSUpdate")
    end
  end,
})

vim.api.nvim_create_user_command("PackUpdate", function()
  vim.pack.update()
end, {})

vim.pack.add(plugins, { load = true, confirm = false })
require("kanagawa").setup({
  colors = {
    theme = {
      all = {
        ui = { bg_gutter = "none" },
      },
    },
  },
  overrides = function(colors)
    local ui = colors.theme.ui
    -- Keep bordered floats flush with the editor, without dark surrounds.
    return {
      NormalFloat = { fg = ui.fg, bg = ui.bg },
      FloatBorder = { fg = ui.float.fg_border, bg = ui.bg },
      FloatTitle = { fg = ui.special, bg = ui.bg },
      Pmenu = { fg = ui.fg, bg = ui.bg },
      PmenuKind = { fg = ui.fg_dim, bg = ui.bg },
      PmenuExtra = { fg = ui.special, bg = ui.bg },
      PmenuSbar = { bg = ui.bg },
      BlinkCmpMenuBorder = { link = "FloatBorder" },
      BlinkCmpDocSeparator = { link = "FloatBorder" },
    }
  end,
})
if vim.env.TERM_PROGRAM == "rex" then
  -- Leave 'background' unset so Neovim follows Rex between light and dark.
  vim.cmd.colorscheme("rex")
else
  -- Fixed dark palette to match Ghostty.
  vim.opt.background = "dark"
  vim.cmd.colorscheme("kanagawa-dragon")
end

require("nvim-treesitter").install(treesitter_languages)
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("treesitter.setup", { clear = true }),
  callback = function(args)
    local buf = args.buf
    local filetype = args.match
    local language = vim.treesitter.language.get_lang(filetype) or filetype

    if not vim.treesitter.language.add(language) then
      return
    end

    vim.treesitter.start(buf, language)
    vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end,
})

vim.keymap.set("n", "[c", function()
  require("treesitter-context").go_to_context(vim.v.count1)
end, { silent = true })

for server, config in pairs(lsps) do
  vim.lsp.config(server, config)
end

vim.lsp.enable(vim.tbl_keys(lsps))
vim.lsp.document_color.enable(false)

-- Cap informational floats; long documentation wraps instead of spanning the editor.
local float_max_width = 80
vim.diagnostic.config({ float = { max_width = float_max_width } })
vim.keymap.set("n", "K", function()
  vim.lsp.buf.hover({ max_width = float_max_width })
end, { desc = "LSP hover" })
vim.keymap.set("i", "<C-s>", function()
  vim.lsp.buf.signature_help({ max_width = float_max_width })
end, { desc = "LSP signature help" })

require("blink.cmp").setup({
  keymap = { preset = "default" },
  cmdline = { enabled = false },
  completion = {
    menu = {
      winhighlight = "Normal:Normal,FloatBorder:FloatBorder,CursorLine:BlinkCmpMenuSelection,Search:None",
    },
    documentation = {
      window = {
        max_width = float_max_width,
        winhighlight = "Normal:Normal,FloatBorder:FloatBorder,EndOfBuffer:Normal",
      },
    },
  },
  signature = {
    window = {
      max_width = float_max_width,
      winhighlight = "Normal:Normal,FloatBorder:FloatBorder",
    },
  },
})

require("conform").setup({
  format_after_save = { lsp_format = "fallback" },
  formatters_by_ft = formatters_by_ft,
  formatters = {
    biome = { require_cwd = true },
  },
})

require("mini.icons").setup()
require("mini.icons").mock_nvim_web_devicons()

require("diffview").setup()
vim.keymap.set("n", "<leader>gd", "<cmd>DiffviewOpen<cr>", { desc = "Review changes, including new files" })
vim.keymap.set("n", "<leader>gD", "<cmd>DiffviewOpen HEAD<cr>", { desc = "Review tracked changes against HEAD" })
vim.keymap.set("n", "<leader>gc", "<cmd>DiffviewClose<cr>", { desc = "Close diff review" })
vim.keymap.set("n", "<leader>gr", "<cmd>DiffviewRefresh<cr>", { desc = "Refresh diff review" })

local pick = require("mini.pick")

pick.setup({
  window = {
    config = function()
      local height = math.max(1, math.floor(0.5 * vim.o.lines))
      local width = math.max(1, math.floor(0.5 * vim.o.columns))
      return {
        anchor = "NW",
        height = height,
        width = width,
        row = math.floor(0.5 * (vim.o.lines - height)),
        col = math.floor(0.5 * (vim.o.columns - width)),
      }
    end,
  },
})

vim.keymap.set("n", "<C-p>", pick.builtin.files, { desc = "Find files" })
vim.keymap.set("n", "<C-g>", pick.builtin.grep, { desc = "Grep, then filter results" })
vim.keymap.set("n", "<C-l>", pick.builtin.grep_live, { desc = "Live grep" })

require("nvim-ts-autotag").setup()
require("nvim-autopairs").setup()
require("ts-comments").setup()
require("nvim-surround").setup()
