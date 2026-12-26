-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- which-key — 按下前缀键后弹出可用键位速查
-- 映射本体都在各自模块里定义，这里只补分组标签
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

require("which-key").setup({
    win = { border = "rounded" },
    -- 不收 <C-c> 开头的映射（Neogit 提交编辑器的 <c-c><c-c> 提交 / <c-c><c-k> 放弃）。
    -- 否则 which-key 会给 <C-c> 挂触发器，在 getchar() 里等第二个键，而 <C-c>
    -- 在 getchar() 里会被当成中断，which-key 直接退出，两次 <C-c> 都被吞掉。
    filter = function(mapping)
        return not (mapping.lhs and mapping.lhs:lower():find("^<c%-c>"))
    end,
    spec = {
        { "<leader>a", group = "Outline" },
        { "<leader>b", group = "Buffers" },
        { "<leader>c", group = "Code (LSP)" },
        { "<leader>d", group = "Debug (DAP)", mode = { "n", "v" } },
        { "<leader>f", group = "Find / Format / Terminal" },
        { "<leader>g", group = "Goto (LSP)" },
        { "<leader>G", group = "Git" },
        { "<leader>i", group = "Inlay hints" },
        { "<leader>n", group = "Neogit" },
        { "<leader>r", group = "Rename" },
        { "<leader>s", group = "Search / Symbols / Split", mode = { "n", "v" } },
        { "<leader>t", group = "Terminal slots / Pickers" },
        { "<leader>T", group = "Toggle (snacks)" },
        { "<leader>w", group = "Window (press w alone to save)" },
        { "<leader>z", group = "Zen / Zoom" },
        { "gs", group = "Surround" },
    },
})
