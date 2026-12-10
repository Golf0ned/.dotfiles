--
-- Settings
--

-- Leader
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- Line
vim.o.number = true
vim.o.relativenumber = true
vim.o.signcolumn = "yes"
vim.o.cursorline = true
vim.o.wrap = false

-- Indent
vim.o.tabstop = 4
vim.o.softtabstop = 4
vim.o.shiftwidth = 4
vim.o.expandtab = true
vim.o.smartindent = true

-- Undo
vim.o.swapfile = false
vim.o.backup = false
vim.o.undodir = os.getenv("HOME") .. "/.vim/undodir"
vim.o.undofile = true

-- Colors
vim.o.termguicolors = true
vim.cmd([[let &t_Cs = "\e[4:3m"]])
vim.cmd([[let &t_Ce = "\e[4:0m"]])

--
-- Keymaps
--

-- Clear search highlight
vim.keymap.set("n", "<esc>", "<cmd>noh<cr>")

-- Centering
vim.keymap.set("n", "n", "nzzzv")
vim.keymap.set("n", "N", "Nzzzv")
vim.keymap.set("n", "<C-d>", "<C-d>zz")
vim.keymap.set("n", "<C-u>", "<C-u>zz")

-- LSP
vim.keymap.set("n", "gl", "<cmd>lua vim.diagnostic.open_float()<cr>")
vim.keymap.set("n", "[d", function()
    vim.diagnostic.jump({ count = -1, float = true })
end)
vim.keymap.set("n", "]d", function()
    vim.diagnostic.jump({ count = 1, float = true })
end)

-- Move lines in visual
vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv")
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv")

-- Yank to clipboard
vim.keymap.set({ "n", "v" }, "<leader>y", [["+y]])
vim.keymap.set({ "n", "v" }, "<leader>Y", [["+Y]])

-- Retain buffer on paste
vim.keymap.set("x", "<leader>p", [["_dP]])

-- Delete to void
vim.keymap.set({ "n", "v" }, "<leader>d", [["_d]])

-- Join keeps line
vim.keymap.set("n", "J", "mzJ`z")

-- Indent width
for _, n in ipairs({ 2, 4, 8 }) do
    vim.keymap.set("n", "<leader>;i" .. n, function()
        vim.o.tabstop = n
        vim.o.softtabstop = n
        vim.o.shiftwidth = n
    end, { desc = "Indent width " .. n })
end

-- Toggle linewrap
vim.keymap.set("n", "<leader>;w", function()
    local on = not vim.wo.wrap
    vim.wo.wrap = on
    vim.wo.linebreak = on
    vim.wo.breakindent = on
    vim.wo.breakindentopt = on and "list:-1,min:20" or ""
end, { desc = "Toggle line wrap" })

-- Presenter mode (i have used this once!)
local presenter_prev
vim.keymap.set("n", "<leader>;;", function()
    if presenter_prev then
        vim.o.background = presenter_prev.bg
        vim.cmd.colorscheme(presenter_prev.scheme)
        presenter_prev = nil
    else
        presenter_prev = { bg = vim.o.background, scheme = vim.g.colors_name or "default" }
        vim.o.background = "light"
        vim.cmd.colorscheme("retrobox")
    end
end, { desc = "Toggle presenter mode" })

-- Open config
vim.keymap.set("n", "<leader>;n", function()
    vim.cmd("edit " .. vim.fn.stdpath("config") .. "/init.lua")
end)

--
-- Plugins
-- (switching to vim.pack eventually)
--
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
    local lazyrepo = "https://github.com/folke/lazy.nvim.git"
    local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
    if vim.v.shell_error ~= 0 then
        vim.api.nvim_echo({
            { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
            { out,                            "WarningMsg" },
            { "\nPress any key to exit..." },
        }, true, {})
        vim.fn.getchar()
        os.exit(1)
    end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
    spec = {
        --
        -- 0. Collections
        --
        {
            "nvim-mini/mini.nvim",
            config = function()
                require("mini.ai").setup()
                require("mini.diff").setup()
                require("mini.git").setup()
                require("mini.icons").setup()
                require("mini.statusline").setup()
                require("mini.surround").setup()
            end,
        },

        --
        -- 1. Editor
        --
        {
            "HiPhish/rainbow-delimiters.nvim",
            config = function()
                require("rainbow-delimiters.setup").setup({
                    -- skip scratch buffers: fff reuses one preview buffer and the re-attach overflows the stack
                    condition = function(bufnr)
                        return vim.bo[bufnr].buftype == ""
                    end,
                    highlight = {
                        "RainbowDelimiterYellow",
                        "RainbowDelimiterViolet",
                        "RainbowDelimiterBlue",
                    },
                })
            end,
        },
        {
            "saghen/blink.indent",
            opts = {
                scope = {
                    highlights = { "BlinkIndentScope" },
                },
            },
        },
        {
            "MeanderingProgrammer/render-markdown.nvim",
            dependencies = { "nvim-mini/mini.nvim" },
            ft = "markdown",
            opts = {},
        },

        --
        -- 2. Navigation
        --
        {
            "dmtrKovalenko/fff.nvim",
            build = function()
                require("fff.download").download_or_build_binary()
            end,
            opts = {
                select = {
                    select_window = function(_, _)
                        return nil
                    end,
                },
            },
            keys = {
                {
                    "<leader>sf",
                    function()
                        require("fff").find_files()
                    end,
                    desc = "Find files",
                },
                {
                    "<leader>sg",
                    function()
                        require("fff").live_grep()
                    end,
                    desc = "Live grep",
                },
            },
        },
        {
            "stevearc/oil.nvim",
            dependencies = { "nvim-mini/mini.nvim" },
            lazy = false,
            opts = {
                watch_for_changes = true,
                keymaps = {
                    ["-"] = { "actions.parent", mode = "n" },
                    ["_"] = { "actions.open_cwd", mode = "n" },
                    ["<C-h>"] = false,
                    ["<C-l>"] = false,
                },
                view_options = {
                    show_hidden = true,
                },
                win_options = {
                    signcolumn = "yes",
                    winbar = "%{v:lua.require('oil').get_current_dir()}",
                },
            },
            keys = {
                { "-", "<cmd>Oil<cr>", desc = "Open parent directory" },
            },
        },
        {
            "ThePrimeagen/harpoon",
            branch = "harpoon2",
            dependencies = { "nvim-lua/plenary.nvim" },
            config = function()
                local harpoon = require("harpoon")
                harpoon:setup()

                vim.keymap.set("n", "<leader>hh", function()
                    harpoon.ui:toggle_quick_menu(harpoon:list())
                end)
                vim.keymap.set("n", "<leader>ha", function()
                    harpoon:list():add()
                end)
                for i = 1, 5 do
                    vim.keymap.set("n", "<leader>h" .. i, function()
                        harpoon:list():select(i)
                    end)
                end
            end,
        },
        {
            "christoomey/vim-tmux-navigator",
            keys = {
                { "<c-h>",  "<cmd><C-U>TmuxNavigateLeft<cr>" },
                { "<c-j>",  "<cmd><C-U>TmuxNavigateDown<cr>" },
                { "<c-k>",  "<cmd><C-U>TmuxNavigateUp<cr>" },
                { "<c-l>",  "<cmd><C-U>TmuxNavigateRight<cr>" },
                { "<c-\\>", "<cmd><C-U>TmuxNavigatePrevious<cr>" },
            },
        },

        --
        -- 3. Treesitter
        --
        {
            "nvim-treesitter/nvim-treesitter",
            build = ":TSUpdate",
            config = function()
                local function treesitter_try_attach(buf, language)
                    if not vim.treesitter.language.add(language) then
                        return
                    end
                    vim.treesitter.start(buf, language)
                end

                local available_parsers = require("nvim-treesitter").get_available()
                vim.api.nvim_create_autocmd("FileType", {
                    callback = function(args)
                        local buf, filetype = args.buf, args.match

                        local language = vim.treesitter.language.get_lang(filetype)
                        if not language then
                            return
                        end

                        local installed_parsers = require("nvim-treesitter").get_installed("parsers")

                        if vim.tbl_contains(installed_parsers, language) then
                            treesitter_try_attach(buf, language)
                        elseif vim.tbl_contains(available_parsers, language) then
                            require("nvim-treesitter").install(language):await(function()
                                treesitter_try_attach(buf, language)
                            end)
                        else
                            treesitter_try_attach(buf, language)
                        end
                    end,
                })
            end,
        },

        --
        -- 4. LSP
        --
        {
            "neovim/nvim-lspconfig",
            dependencies = {
                { "saghen/blink.cmp" },
                { "mason-org/mason.nvim",           opts = {} },
                { "mason-org/mason-lspconfig.nvim", opts = {} },
            },
            event = { "BufReadPre", "BufNewFile" },
            config = function()
                vim.lsp.config("*", {
                    capabilities = require("blink.cmp").get_lsp_capabilities(),
                })

                local servers = {
                    basedpyright = {
                        settings = {
                            basedpyright = {
                                analysis = {
                                    typeCheckingMode = "off",
                                },
                            },
                        },
                    },
                    clangd = {
                        init_options = {
                            fallbackFlags = {
                                "-std=c++23",
                            },
                        },
                    },
                }

                for server, config in pairs(servers) do
                    vim.lsp.config(server, config)
                end
            end,
        },
        {
            "saghen/blink.cmp",
            version = "1.*",
            opts = {},
        },
        {
            "stevearc/conform.nvim",
            keys = {
                {
                    "<leader>f",
                    function()
                        require("conform").format({ async = true, lsp_format = "fallback" })
                    end,
                },
            },
        },
        {
            "folke/lazydev.nvim",
            ft = "lua",
            opts = {},
        },

        --
        -- 5. Themes
        --
        {
            "folke/tokyonight.nvim",
            priority = 1000,
            -- lazy = true,
            config = function()
                require("tokyonight").setup({
                    style = "night",
                    styles = {
                        keywords = { italic = false },
                    },
                    on_colors = function(colors)
                        colors.git = {
                            add = colors.green,
                            change = colors.yellow,
                            delete = colors.red,
                        }
                    end,
                    on_highlights = function(highlights, colors)
                        highlights.MatchParen = {
                            bg = colors.blue0,
                        }
                    end,
                })

                vim.cmd.colorscheme("tokyonight")
            end,
        },
        {
            "Mofiqul/vscode.nvim",
            -- priority = 1000,
            lazy = true,
            config = function()
                local c = require("vscode.colors").get_colors()
                require("vscode").setup({
                    group_overrides = {
                        RainbowDelimiterViolet = { fg = c.vscPink, bg = "NONE" },
                    },
                })

                -- vim.cmd.colorscheme("vscode")
            end,
        },
        { "EdenEast/nightfox.nvim", lazy = true },
        { "vague2k/vague.nvim",     lazy = true },

        --
        -- 6. Experimental
        --
        {
            "nvim-treesitter/nvim-treesitter-context",
            opts = {},
        },
    },
})
