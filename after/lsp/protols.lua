-- Protols: Protocol Buffer Language Server
-- Handles .proto file syntax highlighting, completion, diagnostics, and navigation
return {
    -- 检测项目根目录的标记
    root_markers = { "protols.toml", "buf.yaml", "proto", ".git" },
    -- include_paths 是静态的，直接给 init_options。原来在 before_init 里整表替换
    -- config.init_options，但那时 initializationOptions 已经取走了旧值，等于没发
    init_options = {
        include_paths = {
            -- proto 是标准目录（项目根会自动检测）
            "proto",
            -- 也尝试当前工作目录
            ".",
        },
    },
    settings = {
        protols = {
            enable = true,
        },
    },
}
