-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
-- DiffTool — Neovim 0.12 built-in directory/file diff
-- No plugin needed, just :packadd
-- ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

-- Load the built-in difftool plugin
vim.cmd.packadd("nvim.difftool")

-- Keymaps for DiffTool
local map = vim.keymap.set

-- 任意两个文件/目录比较直接用 :DiffTool <left> <right>（自带路径补全），
-- 不占键位；<leader>Gd（vs index，可 do/dp 暂存）在 plugins/git.lua

-- Quick diff: current file vs git HEAD
map("n", "<leader>GD", function()
    local file = vim.api.nvim_buf_get_name(0)
    if file == "" then
        vim.notify("No file in current buffer", vim.log.levels.WARN)
        return
    end
    -- Use git show to get HEAD version, write to temp
    -- `HEAD:<path>` 的 path 相对仓库根；写成 `HEAD:./name` 并在文件所在目录执行，
    -- 就和 cwd 在不在仓库根无关了
    local obj = vim.system(
        { "git", "show", "HEAD:./" .. vim.fn.fnamemodify(file, ":t") },
        { text = true, cwd = vim.fn.fnamemodify(file, ":h") }
    ):wait()
    if obj.code ~= 0 then
        vim.notify("Not a git-tracked file or not in a git repo", vim.log.levels.WARN)
        return
    end
    -- 保留原扩展名，左侧 HEAD 版本才能识别 filetype、有语法高亮
    local ext = vim.fn.fnamemodify(file, ":e")
    local tmp = vim.fn.tempname() .. (ext ~= "" and "." .. ext or "")
    local f = io.open(tmp, "w")
    if f then
        f:write(obj.stdout)
        f:close()
    end
    -- 0.13 起模块名从 nvim.difftool 改为 difftool
    require("difftool").open(tmp, file, {
        rename = { detect = true, similarity = 0.5 },
    })
end, { desc = "DiffTool: Current file vs HEAD" })

-- Git difftool integration (for use as external difftool)
-- Add to your .gitconfig:
--   [difftool "nvim"]
--     cmd = nvim -c "packadd nvim.difftool" -c "DiffTool $LOCAL $REMOTE"
--   [diff]
--     tool = nvim
