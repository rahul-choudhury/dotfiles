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
  { src = "https://github.com/nvim-treesitter/nvim-treesitter.git" },
  { src = "https://github.com/nvim-treesitter/nvim-treesitter-context.git" },
  { src = "https://github.com/neovim/nvim-lspconfig.git" },
  { src = "https://github.com/saghen/blink.cmp.git", version = vim.version.range("1") },
  { src = "https://github.com/stevearc/conform.nvim.git" },
  { src = "https://github.com/nvim-mini/mini.nvim" },
  { src = "https://github.com/tpope/vim-fugitive.git" },
  { src = "https://github.com/tpope/vim-sleuth.git" },
  { src = "https://github.com/windwp/nvim-ts-autotag.git" },
  { src = "https://github.com/windwp/nvim-autopairs.git" },
  { src = "https://github.com/folke/ts-comments.nvim.git" },
}

local lsps = {
  gopls = {},
  vtsls = {
    settings = {
      vtsls = { autoUseWorkspaceTsdk = true },
      -- Same as Zed: the server adds call parentheses (with parameter
      -- placeholders), so blink doesn't have to guess them in JSX/TSX.
      typescript = { suggest = { completeFunctionCalls = true } },
      javascript = { suggest = { completeFunctionCalls = true } },
    },
  },
  eslint = {},
  tailwindcss = {
    settings = {
      tailwindCSS = {
        classFunctions = { "cva", "cx" },
      },
    },
  },
  -- Tailwind's build of the CSS server: same features, but it knows
  -- Tailwind's at-rules (@apply, @theme, @utility…) instead of flagging them.
  cssls = {
    cmd = { "css-language-server", "--stdio" },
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
  formatters_by_ft[filetype] = { "oxfmt", "prettier", stop_after_first = true }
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

if vim.fn.has("mac") == 0 and not os.getenv("DISPLAY") and not os.getenv("WAYLAND_DISPLAY") then
  vim.g.clipboard = "osc52"
end

vim.keymap.set({ "n", "v" }, "<leader>y", [["+y]])
vim.keymap.set({ "n", "v" }, "<leader>Y", [["+Y]])
vim.keymap.set("n", "<leader>q", "<cmd>cclose<cr>", { desc = "Close quickfix list" })
vim.keymap.set("n", "-", "<Plug>(nvim-dir-up)", { desc = "Open parent directory" })

vim.api.nvim_create_autocmd("TextYankPost", {
  group = vim.api.nvim_create_augroup("highlight-yank", { clear = true }),
  callback = function()
    vim.hl.hl_op()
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
vim.cmd.colorscheme("rex")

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

for server, config in pairs(lsps) do
  vim.lsp.config(server, config)
end

vim.lsp.enable(vim.tbl_keys(lsps))
vim.lsp.document_color.enable(false)

require("blink.cmp").setup({
  cmdline = { enabled = false },
})

require("conform").setup({
  format_after_save = true,
  formatters_by_ft = formatters_by_ft,
  formatters = {
    oxfmt = { require_cwd = true },
    prettier = { require_cwd = true },
  },
})

local pick = require("mini.pick")

pick.setup({
  -- Plain file names, no icons.
  source = { show = pick.default_show },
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
require("mini.surround").setup()
