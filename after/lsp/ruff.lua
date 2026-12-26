local python = require("core.python")

return {
    root_markers = python.root_markers,
    before_init = function(params, config)
        python.apply_ruff_init_options(config, config.root_dir)
        -- before_init 运行时 params.initializationOptions 已经取走了旧的
        -- config.init_options（ruff 默认是 nil），回调里新建的表不会自动带上，
        -- 必须写回 params，否则 interpreter / configurationPreference 根本发不出去
        params.initializationOptions = config.init_options
    end,
    on_attach = function(client)
        -- Hover 交给 basedpyright，避免两个 Python LSP 抢同一个能力。
        client.server_capabilities.hoverProvider = false
    end,
}
