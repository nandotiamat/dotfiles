return {
    {
        "mason-org/mason.nvim",
        opts = {}
    },
    {
        "mason-org/mason-lspconfig.nvim",
        opts = {},
        dependencies = {
            { "mason-org/mason.nvim", opts = {} },
            "neovim/nvim-lspconfig",
            "saghen/blink.cmp",
        },
        config = function()
            local lspconfig = require("lspconfig")
            local mason_lspconfig = require("mason-lspconfig")
            
            -- Recupera le capabilities di Blink
            local blink_capabilities = require('blink.cmp').get_lsp_capabilities()

            mason_lspconfig.setup({
                ensure_installed = { "clangd", "lua_ls" },
                handlers = {
                    -- 1. Handler di default
                    function(server_name)
                        lspconfig[server_name].setup({
                            capabilities = blink_capabilities
                        })
                    end,
                    
                    -- 2. Handler SPECIFICO per clangd
                    ["clangd"] = function()
                        lspconfig.clangd.setup({
                            cmd = {
                                "clangd",
                                "--background-index",
                                "--clang-tidy",
                                "--header-insertion=iwyu",
                                "--completion-style=detailed",
                                "--function-arg-placeholders",
                                "--fallback-style=llvm",
                            },
                            -- Uniamo le capabilities di base con il fix dell'encoding
                            capabilities = vim.tbl_deep_extend("force", blink_capabilities, {
                                offsetEncoding = { "utf-16" },
                            }),
                        })
                    end,
                }
            })
        end
    }
}
