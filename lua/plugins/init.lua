-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- Plugin management via lazy.nvim
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
    local result = vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "--branch=stable",
        "https://github.com/folke/lazy.nvim.git",
        lazypath,
    })
    if vim.v.shell_error ~= 0 then
        error("Failed to install lazy.nvim:\n" .. result)
    end
end
vim.opt.rtp:prepend(lazypath)

local function config(name)
    return function()
        require("plugins." .. name)
    end
end

require("lazy").setup({
    spec = {
        -- 启动期基础设施：quickfile/bigfile 必须赶在首次读文件前启用。
        {
            "folke/snacks.nvim",
            lazy = false,
            priority = 1000,
            config = config("snacks"),
        },

        -- 读文件前注册 FileType/LSP 回调，避免错过首个 buffer。
        {
            "nvim-treesitter/nvim-treesitter",
            branch = "main",
            -- Keep installed parsers compatible with the plugin's queries.
            -- 不用 ":TSUpdate"：它是异步的，headless 更新（nvim --headless +Lazy update）
            -- 时进程会先退出，查询文件已经是新的、parser 还是旧的，ui2 命令行高亮会报
            -- "Impossible pattern"。这里同步等编译完成。
            build = function()
                require("nvim-treesitter").update():wait(300000)
            end,
            event = { "BufReadPre", "BufNewFile" },
            dependencies = {
                { "nvim-treesitter/nvim-treesitter-textobjects", branch = "main" },
            },
            config = config("treesitter"),
        },
        {
            "saghen/blink.cmp",
            version = "1.*",
            event = { "BufReadPre", "BufNewFile", "InsertEnter", "CmdlineEnter" },
            config = config("completion"),
        },
        {
            "neovim/nvim-lspconfig",
            -- 只需要它在 rtp 上提供 lsp/*.lua；blink 自己在读文件前加载，
            -- mason 的 bin 目录由 core/options.lua 直接加进 PATH，都不必在启动时拉起。
            lazy = false,
        },
        {
            "folke/lazydev.nvim",
            ft = "lua",
            config = config("lazydev"),
        },
        {
            -- setup() 内部完成 vim.lsp.config + vim.lsp.enable("zig_analyzer")
            "jinzhongjia/zig-analyzer.nvim",
            ft = { "zig", "zon" },
            opts = {},
        },
        {
            "nvim-mini/mini.diff",
            event = { "BufReadPre", "BufNewFile" },
            config = config("diff"),
        },

        -- UI：启动完成后再加载，不阻塞首屏。
        {
            "nvim-lualine/lualine.nvim",
            event = "VeryLazy",
            dependencies = { "nvim-tree/nvim-web-devicons" },
            init = function()
                -- lualine 加载前先占位空白，避免首屏闪一下默认状态栏
                vim.o.statusline = " "
            end,
            config = config("statusline"),
        },
        {
            "akinsho/bufferline.nvim",
            event = "VeryLazy",
            dependencies = { "nvim-tree/nvim-web-devicons" },
            config = config("bufferline"),
        },
        {
            "folke/which-key.nvim",
            event = "VeryLazy",
            config = config("which-key"),
        },
        {
            "nvim-mini/mini.surround",
            keys = {
                { "gsa", mode = { "n", "x" } },
                "gsd",
                "gsf",
                "gsF",
                "gsh",
                "gsr",
                "gsn",
            },
            config = config("surround"),
        },

        -- 命令/按键触发的低频功能。
        {
            "nvim-tree/nvim-tree.lua",
            cmd = { "NvimTreeOpen", "NvimTreeToggle", "NvimTreeFocus", "NvimTreeFindFile" },
            keys = {
                { "<leader>e", "<cmd>NvimTreeToggle<cr>", desc = "NvimTree" },
                { "<leader>fe", "<cmd>NvimTreeFocus<cr>", desc = "File explorer (focus)" },
            },
            dependencies = { "nvim-tree/nvim-web-devicons" },
            init = function()
                vim.g.loaded_netrw = 1
                vim.g.loaded_netrwPlugin = 1
                vim.api.nvim_create_autocmd("VimEnter", {
                    group = vim.api.nvim_create_augroup("NvimTreeDirOpen", { clear = true }),
                    callback = function()
                        local arg = vim.fn.argv(0)
                        if arg ~= "" and vim.fn.isdirectory(arg) == 1 then
                            require("lazy").load({ plugins = { "nvim-tree.lua" } })
                            vim.cmd.NvimTreeOpen()
                        end
                    end,
                })
            end,
            config = config("file-explorer"),
        },
        {
            "hedyhli/outline.nvim",
            cmd = { "Outline", "OutlineOpen", "OutlineFocus" },
            keys = {
                { "<leader>ao", "<cmd>Outline<cr>", desc = "Toggle outline" },
                { "<leader>aO", "<cmd>OutlineFocus<cr>", desc = "Outline focus" },
            },
            config = config("outline"),
        },
        {
            "jinzhongjia/LspUI.nvim",
            event = "LspAttach",
            keys = {
                "K",
                "<leader>rn",
                "<leader>ca",
                "<leader>gd",
                "<leader>gD",
                "<leader>gi",
                "<leader>gr",
                "<leader>gy",
                "<leader>gk",
                "<leader>gj",
                "<leader>gh",
                "<leader>gl",
            },
            config = config("lspui"),
        },
        {
            "folke/flash.nvim",
            keys = {
                { "s", mode = { "n", "x", "o" } },
                { "S", mode = { "n", "x", "o" } },
            },
            config = config("flash"),
        },
        {
            "Wansmer/treesj",
            keys = { "<leader>m" },
            config = config("treesj"),
        },
        {
            "mason-org/mason.nvim",
            cmd = {
                "Mason",
                "MasonInstall",
                "MasonUninstall",
                "MasonUpdate",
                "MasonLog",
                "MasonInstallAll",
                "MasonUpdateAll",
                "MasonStatus",
            },
            config = config("mason"),
        },
        {
            "tpope/vim-fugitive",
            cmd = { "Git", "G", "Gdiffsplit", "Gread", "Gwrite" },
            keys = {
                "<leader>Gg",
                "<leader>Gc",
                "<leader>Gp",
                "<leader>GP",
                "<leader>Gb",
                "<leader>Gf",
                "<leader>Gw",
                "<leader>Gr",
                "<leader>Gd",
            },
            config = config("git"),
        },
        {
            "NeogitOrg/neogit",
            cmd = "Neogit",
            keys = { "<leader>ng" },
            dependencies = { "nvim-lua/plenary.nvim", "folke/snacks.nvim" },
            config = config("neogit"),
        },
        {
            "jinzhongjia/ai-gitcommit.nvim",
            ft = "gitcommit",
            cmd = "AICommit",
            opts = {},
        },
        {
            "stevearc/conform.nvim",
            cmd = "ConformInfo",
            config = config("format"),
        },
        {
            "mfussenegger/nvim-dap",
            keys = {
                "<leader>db",
                "<leader>dB",
                "<leader>dl",
                "<leader>dc",
                "<leader>dn",
                "<leader>dp",
                "<leader>dt",
                "<leader>dr",
                "<leader>dj",
                "<leader>di",
                "<leader>do",
                "<leader>dO",
                "<leader>dR",
                "<leader>du",
                { "<leader>de", mode = { "n", "v" } },
                "<leader>dC",
                "<leader>dg",
                "<leader>dw",
                "<F5>",
                "<F10>",
                "<F11>",
                "<F12>",
            },
            dependencies = {
                "nvim-neotest/nvim-nio",
                "rcarriga/nvim-dap-ui",
            },
            config = config("dap"),
        },

        -- 事件和文件类型触发。
        {
            "saghen/blink.pairs",
            version = "*",
            event = "InsertEnter",
            dependencies = { "saghen/blink.lib" },
            -- 使用 Cargo 构建；当前 blink.lib 的下载任务完成后仍会超时。
            build = function()
                require("blink.pairs").build():wait(60000)
            end,
            config = config("pairs"),
        },
        {
            "zbirenbaum/copilot.lua",
            event = "InsertEnter",
            config = config("copilot"),
        },
        {
            "hat0uma/csvview.nvim",
            ft = { "csv", "tsv" },
            config = config("csvview"),
        },
        {
            "MeanderingProgrammer/render-markdown.nvim",
            ft = { "markdown" },
            dependencies = {
                "nvim-treesitter/nvim-treesitter",
                "saghen/blink.cmp",
            },
            config = config("markdown"),
        },
    },
    defaults = {
        lazy = true,
        version = false,
    },
    dev = {
        path = "~/code",
        fallback = true,
    },
    install = {
        colorscheme = { "vsmin", "habamax" },
    },
    checker = {
        enabled = false,
    },
    change_detection = {
        notify = false,
    },
    ui = {
        border = "rounded",
    },
    performance = {
        rtp = {
            disabled_plugins = {
                "gzip",
                "matchit",
                "matchparen",
                "netrwPlugin",
                "tarPlugin",
                "tohtml",
                "tutor",
                "zipPlugin",
            },
        },
    },
})

-- 仓库内置模块和基于 Snacks 的轻量键位不进入插件依赖图。
require("plugins.terminal")
require("plugins.ui2")
require("plugins.difftool")
require("plugins.implements")
require("plugins.todo")
