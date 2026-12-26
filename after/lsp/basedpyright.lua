local python = require("core.python")

return {
    root_markers = python.root_markers,
    -- settings 在 before_init 之后才赋给 client.settings，这里原地改即可生效
    before_init = function(_, config)
        python.apply_lsp_settings(config, config.root_dir)
    end,
    settings = {
        basedpyright = {
            analysis = {
                autoSearchPaths = true,
                useLibraryCodeForTypes = true,
                diagnosticMode = "openFilesOnly",
                typeCheckingMode = "off",
            },
        },
    },
}
