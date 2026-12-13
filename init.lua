-- ============================================================================
-- 1. Globals
-- ============================================================================
vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.g.have_nerd_font = true
vim.env.CC = "gcc"

require("vim._core.ui2").enable({})

vim.schedule(function()
    vim.o.clipboard = "unnamedplus"
end)

if os.getenv("SSH_TTY") then
    local osc52 = require("vim.ui.clipboard.osc52")
    local function paste() -- many terminals block OSC52 reads, so fall back to the unnamed register
        return { vim.split(vim.fn.getreg('"'), "\n"), vim.fn.getregtype('"') }
    end
    vim.g.clipboard = {
        name = "OSC 52",
        copy = { ["+"] = osc52.copy("+"), ["*"] = osc52.copy("*") },
        paste = { ["+"] = paste, ["*"] = paste },
    }
end

-- ============================================================================
-- 2. Options
-- ============================================================================
local opt = vim.opt
opt.cmdheight = 0
opt.signcolumn = "yes"
opt.cursorline = true
opt.colorcolumn = "90"
opt.scrolloff = 10
opt.lazyredraw = true
opt.winborder = "rounded"
opt.list = true
opt.listchars = { tab = "» ", trail = " ", nbsp = "␣" }
opt.fillchars = { horiz = "─", horizup = "┴", horizdown = "┬" }
opt.wrap = false
opt.linebreak = true
opt.breakindent = true
opt.showbreak = "↪  "
opt.expandtab = true
opt.shiftwidth = 4
opt.tabstop = 4
opt.ignorecase = true
opt.smartcase = true
opt.inccommand = "split"
opt.splitright = true
opt.splitbelow = true
opt.diffopt:append("vertical")
opt.diffopt:append("linematch:60")
opt.undofile = true
opt.swapfile = false
opt.writebackup = false
opt.confirm = true
opt.updatetime = 250
opt.timeoutlen = 300
opt.completeopt = "menu,menuone,noselect"
opt.pumheight = 15

-- ============================================================================
-- 3. Filetypes
-- ============================================================================
vim.filetype.add({
    extension = {
        yml = "yaml.ansible",
        yaml = "yaml.ansible",
    },
    pattern = {
        [".*%.ps1%.j2"] = "ps1.jinja",
    },
})

-- ============================================================================
-- 4. Plugins
-- ============================================================================
vim.pack.add({
    { src = "https://github.com/rebelot/kanagawa.nvim" },
    { src = "https://github.com/mason-org/mason.nvim" },
    { src = "https://github.com/neovim/nvim-lspconfig" },
    { src = "https://github.com/mason-org/mason-lspconfig.nvim" },
    { src = "https://github.com/saghen/blink.cmp",                version = vim.version.range("1.*") },
    { src = "https://github.com/nvim-treesitter/nvim-treesitter", branch = "main",                   build = ":TSUpdate" },
    { src = "https://github.com/lewis6991/gitsigns.nvim" },
    { src = "https://github.com/mariusschaffner/gg.nvim" },
    { src = "https://github.com/folke/snacks.nvim" },
    { src = "https://github.com/windwp/nvim-autopairs" },
})

-- ============================================================================
-- 5. Colorscheme
-- ============================================================================
require("kanagawa").setup({
    colors = { theme = { all = { ui = { bg_gutter = "none" } } } },
    overrides = function()
        return {
            ["@lsp.type.variable.ps1"] = { fg = "#ef596e" },
            Normal = { fg = "#FFFEFE" },
            CursorLine = { bg = "#3e4452" },
            Visual = { bg = "#4b6584" },
            NormalFloat = { bg = "NONE" },
            FloatBorder = { fg = "#00f2ff", bg = "NONE" },
            FloatTitle = { bg = "NONE" },
            PMenu = { bg = "NONE" },
            BlinkCmpMenu = { bg = "NONE" },
            BlinkCmpMenuBorder = { fg = "#00f2ff", bg = "NONE" },
            BlinkCmpDocBorder = { fg = "#820857", bg = "NONE" },
            BlinkCmpLabelMatch = { bg = "NONE" },
            StatusLine = { bg = "NONE" },
        }
    end,
})
vim.cmd.colorscheme("kanagawa-wave")

-- ============================================================================
-- 6. Plugin setup
-- ============================================================================
local exclude = { ".git", "venv", ".terraform" }
local vscode = { layout = { preset = "vscode" } }
require("snacks").setup({
    indent = {
        enabled = true,
        char = "│",
        animate = { enabled = false },
        scope = { enabled = true, underline = true },
        chunk = {
            enabled = true,
            char = {
                corner_top = "╭",
                corner_bottom = "╰",
                horizontal = "─",
                vertical = "│",
                arrow = ">",
            },
        },
    },
    picker = {
        enabled = true,
        hidden = true,
        ignored = true,
        layout = { preset = "stacked" },
        layouts = {
            stacked = {
                layout = {
                    box = "vertical",
                    width = 0.8,
                    height = 0.9,
                    border = true,
                    backdrop = false,
                    { win = "input",   height = 1,                  border = "bottom",    title = "{title} {live} {flags}", title_pos = "center" },
                    { win = "list",    title = " Results ",         title_pos = "center", border = "bottom" },
                    { win = "preview", title = "{preview:Preview}", border = false },
                },
            },
        },
        win = {
            input = {
                keys = {
                    ["<C-s>"] = { "edit_split", mode = { "i", "n" } },
                    ["<C-t>"] = { "edit_vsplit", mode = { "i", "n" } },
                },
            },
            list = {
                keys = {
                    ["<C-s>"] = "edit_split",
                    ["<C-t>"] = "edit_vsplit",
                },
            },
        },
        sources = {
            files = {
                layout = {
                    preset = "ivy",
                    hidden = { "preview" },
                    layout = { position = "bottom", preview = false },
                },
                hidden = true,
                ignored = true,
                follow = true,
                exclude = exclude,
            },
            grep = { exclude = exclude },
            grep_word = { exclude = exclude },
            buffers = vscode,
            keymaps = vscode,
            diagnostics = vscode,
            git_branches = vscode,
        },
    },
})

require("nvim-autopairs").setup({})

require("blink.cmp").setup({
    keymap = {
        ["<C-Space>"] = { "show", "fallback" },
        ["<C-e>"] = { "hide", "fallback" },
        ["<CR>"] = { "select_and_accept", "fallback" },
        ["<Tab>"] = { "select_next", "fallback" },
        ["<S-Tab>"] = { "select_prev", "fallback" },
        ["<C-b>"] = { "scroll_documentation_up", "fallback" },
        ["<C-f>"] = { "scroll_documentation_down", "fallback" },
    },
    appearance = { nerd_font_variant = "mono" },
    completion = {
        menu = {
            scrollbar = false,
            border = "rounded",
            draw = {
                columns = {
                    { "label",     "label_description", gap = 1 },
                    { "kind_icon", "kind",              gap = 1 },
                },
                components = {
                    label = {
                        width = { fill = true, max = 60 },
                        text = function(ctx) return ctx.label end,
                    },
                },
            },
        },
        documentation = {
            auto_show = true,
            auto_show_delay_ms = 250,
            treesitter_highlighting = true,
            window = { scrollbar = false, border = "rounded" },
        },
    },
    sources = { default = { "lsp", "path", "buffer" } },
    fuzzy = { implementation = "lua" },
    signature = { enabled = false },
})

require("gitsigns").setup({
    signs = {
        add = { text = "+" },
        change = { text = "~" },
        delete = { text = "_" },
        topdelete = { text = "‾" },
        changedelete = { text = "~" },
    },
})

require("gg").setup({
    gitlab = {
        hosts = {
            ["gitlab.vertec.com"] = {
                token = function() return os.getenv("GITLAB_TOKEN") end,
            },
        },
    },
})

-- ============================================================================
-- 7. LSP & Treesitter
-- ============================================================================
vim.diagnostic.config({
    virtual_text = true,
    severity_sort = true,
    underline = true,
    float = { border = "rounded", source = "if_many" },
    signs = {
        text = {
            [vim.diagnostic.severity.ERROR] = "",
            [vim.diagnostic.severity.WARN] = "",
            [vim.diagnostic.severity.INFO] = "",
            [vim.diagnostic.severity.HINT] = "",
        },
    },
})

-- Servers installed through Mason are enabled automatically; only overrides go here.
vim.lsp.config("ansiblels", {
    settings = {
        ansible = { validation = { lint = { enabled = false } } },
    },
})
require("mason").setup({})
require("mason-lspconfig").setup({ automatic_enable = true })

local treesitter = require("nvim-treesitter")
treesitter.setup({})
treesitter.install({
    "lua", "vim", "vimdoc", "json", "python", "powershell", "terraform",
    "yaml", "markdown", "markdown_inline", "csv", "dockerfile", "gitignore",
})

-- ============================================================================
-- 8. Keymaps
-- ============================================================================
local map = vim.keymap.set
local function picker(name, opts)
    return function() Snacks.picker[name](opts) end
end
local function split_all_buffers()
    local open = {}
    for _, win in ipairs(vim.api.nvim_list_wins()) do
        open[vim.api.nvim_win_get_buf(win)] = true
    end
    for _, buf in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
        if not open[buf.bufnr] then
            vim.cmd("vsplit")
            vim.cmd("buffer " .. buf.bufnr)
        end
    end
end
local mc_ns = vim.api.nvim_create_namespace("nvim.multicursor")
local function clear()
    vim.cmd.nohlsearch()
    vim.api.nvim_buf_clear_namespace(0, mc_ns, 0, -1)
end
local keys = {
    { "n",          "<leader>e",  picker("files"),                       "[E]xplorer" },
    { "n",          "<leader>/",  picker("grep"),                        "[/] Search" },
    { "n",          "<leader>sb", picker("buffers"),                     "[S]earch [B]uffers" },
    { "n",          "<leader>sd", picker("diagnostics"),                 "[S]earch [D]iagnostics" },
    { { "n", "x" }, "<leader>sw", picker("grep_word"),                   "[S]earch [W]ord" },
    { "n",          "<leader>sc", picker("resume"),                      "[S]earch [C]ontinue" },
    { "n",          "<leader>?",  picker("keymaps", { global = false }), "[?] Buffer local keymaps" },
    { "n",          "gd",         picker("lsp_definitions"),             "Goto Definition" },
    { "n",          "gD",         picker("lsp_declarations"),            "Goto Declaration" },
    { "n",          "gr",         picker("lsp_references"),              "References",                              { nowait = true } },
    { "n",          "gI",         picker("lsp_implementations"),         "Goto Implementation" },
    { "n",          "gy",         picker("lsp_type_definitions"),        "Goto T[y]pe Definition" },
    { "n",          "<leader>gg", "<cmd>GG status<cr>",                  "[G]it UI" },
    { "n",          "<leader>gb", "<cmd>Gitsigns blame<cr>",             "[G]it [b]lame" },
    { "n",          "<leader>G",  "<cmd>Gitlab<cr>",                     "[G]itlab" },
    { "n",          "<Esc>",      clear,                                 "Clear search highlights and multicursors" },
    { "n",          "<A-j>",      "<cmd>m .+1<cr>==",                    "Move line down" },
    { "n",          "<A-k>",      "<cmd>m .-2<cr>==",                    "Move line up" },
    { "v",          "<A-j>",      ":m '>+1<cr>gv=gv",                    "Move selection down",                     { silent = true } },
    { "v",          "<A-k>",      ":m '<-2<cr>gv=gv",                    "Move selection up",                       { silent = true } },
    { "n",          "<C-h>",      "<C-w>h",                              "Focus left window" },
    { "n",          "<C-l>",      "<C-w>l",                              "Focus right window" },
    { "n",          "<C-j>",      "<C-w>j",                              "Focus lower window" },
    { "n",          "<C-k>",      "<C-w>k",                              "Focus upper window" },
    { "n",          "<C-A-h>",    "<cmd>vertical resize -2<cr>",         "Resize split left",                       { silent = true } },
    { "n",          "<C-A-l>",    "<cmd>vertical resize +2<cr>",         "Resize split right",                      { silent = true } },
    { "n",          "<C-A-j>",    "<cmd>resize -2<cr>",                  "Resize split down",                       { silent = true } },
    { "n",          "<C-A-k>",    "<cmd>resize +2<cr>",                  "Resize split up",                         { silent = true } },
    { "n",          "<leader>wn", "<cmd>bn<cr>",                         "Next buffer" },
    { "n",          "<leader>wp", "<cmd>bp<cr>",                         "Previous buffer" },
    { "n",          "<leader>ws", split_all_buffers,                     "Split all buffers vertically" },
    { "n",          "<leader>wm", "<cmd>only<cr>",                       "Maximize current buffer" },
    { "n",          "<leader>dd", vim.diagnostic.open_float,             "Show diagnostic" },
    { "n",          "<leader>dl", vim.diagnostic.setloclist,             "Diagnostic list" },
}
for _, k in ipairs(keys) do
    map(k[1], k[2], k[3], vim.tbl_extend("force", { desc = k[4] }, k[5] or {}))
end
for key, hint in pairs({ left = "h", right = "l", up = "k", down = "j" }) do
    map("n", "<" .. key .. ">", '<cmd>echo "Use ' .. hint .. ' to move!!"<cr>')
end

-- ============================================================================
-- 9. Autocommands
-- ============================================================================
local autocmd = vim.api.nvim_create_autocmd
local function augroup(name)
    return vim.api.nvim_create_augroup(name, { clear = true })
end
autocmd("LspAttach", {
    group = augroup("lsp-attach"),
    callback = function(ev)
        local function lmap(lhs, rhs, desc)
            map("n", lhs, rhs, { buffer = ev.buf, silent = true, desc = desc })
        end
        lmap("<leader>rn", vim.lsp.buf.rename, "[R]e[n]ame symbol")
        lmap("<leader>ca", vim.lsp.buf.code_action, "[C]ode [A]ction")
    end,
})

autocmd("FileType", {
    group = augroup("treesitter-start"),
    callback = function(args)
        local lang = vim.treesitter.language.get_lang(args.match)
        if lang and vim.list_contains(treesitter.get_installed(), lang) then
            vim.treesitter.start(args.buf)
        end
    end,
})

autocmd({ "TextYankPost", "TextPutPost" }, {
    desc = "Highlight yanked/put text",
    group = augroup("highlight-yank"),
    callback = function() vim.hl.hl_op() end,
})
