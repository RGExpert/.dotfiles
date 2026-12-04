return {
    "neovim/nvim-lspconfig",
    dependencies = {
        "williamboman/mason.nvim",
        "williamboman/mason-lspconfig.nvim",
        "hrsh7th/cmp-nvim-lsp",
        "hrsh7th/cmp-buffer",
        "hrsh7th/cmp-path",
        "hrsh7th/cmp-cmdline",
        "hrsh7th/nvim-cmp",
        "L3MON4D3/LuaSnip",
        "saadparwaiz1/cmp_luasnip",
        "j-hui/fidget.nvim",
    },

    config = function()
        local cmp = require('cmp')
        local cmp_lsp = require("cmp_nvim_lsp")
        local capabilities = vim.tbl_deep_extend(
            "force",
            {},
            vim.lsp.protocol.make_client_capabilities(),
            cmp_lsp.default_capabilities())

        require("fidget").setup({})
        require("mason").setup()
        require("mason-lspconfig").setup({
            ensure_installed = {
                "lua_ls",
                "rust_analyzer",
                "clangd",
                "ts_ls",
            },
            handlers = {
                function(server_name) -- default handler (optional)
                    require("lspconfig")[server_name].setup {
                        capabilities = capabilities
                    }
                end,

                zls = function()
                    local lspconfig = require("lspconfig")
                    lspconfig.zls.setup({
                        root_dir = lspconfig.util.root_pattern(".git", "build.zig", "zls.json"),
                        settings = {
                            zls = {
                                enable_inlay_hints = true,
                                enable_snippets = true,
                                warn_style = true,
                            },
                        },
                    })
                    vim.g.zig_fmt_parse_errors = 0
                    vim.g.zig_fmt_autosave = 0
                end,

                ["lua_ls"] = function()
                    local lspconfig = require("lspconfig")
                    lspconfig.lua_ls.setup {
                        capabilities = capabilities,
                        settings = {
                            Lua = {
                                runtime = { version = "Lua 5.1" },
                                diagnostics = {
                                    globals = { "bit", "vim", "it", "describe", "before_each", "after_each" },
                                }
                            }
                        }
                    }
                end,

                ["clangd"] = function()
                    local lspconfig = require("lspconfig")
                    lspconfig.clangd.setup({
                        capabilities = capabilities,
                        cmd = { "clangd", "--background-index", "--clang-tidy" },
                        root_dir = lspconfig.util.root_pattern("compile_commands.json", ".git"),
                    })
                end,

                ["vue_ls"] = function()
                    local lspconfig = require("lspconfig")
                    lspconfig.vue_ls.setup({
                        capabilities = capabilities,
                    })
                end,

                ["ts_ls"] = function()
                    vim.notify("ts_ls handler called!", vim.log.levels.INFO)
                    local lspconfig = require("lspconfig")
                    lspconfig.ts_ls.setup({
                        capabilities = capabilities,
                        filetypes = { "javascript", "javascriptreact", "javascript.jsx", "typescript", "typescriptreact", "typescript.tsx", "vue" },
                        init_options = {
                            plugins = {
                                {
                                    name = "@vue/typescript-plugin",
                                    location =
                                    "/home/radug/.local/share/nvim/mason/packages/vue-language-server/node_modules/@vue/typescript-plugin",
                                    languages = { "vue" },
                                },
                            },
                        },
                    })
                end,
            }
        })

        vim.lsp.config('ts_ls', {
            filetypes = { "javascript", "javascriptreact", "javascript.jsx", "typescript", "typescriptreact", "typescript.tsx", "vue" },
            init_options = {
                plugins = {
                    {
                        name = "@vue/typescript-plugin",
                        location =
                        "/home/radug/.local/share/nvim/mason/packages/vue-language-server/node_modules/@vue/typescript-plugin",
                        languages = { "vue" },
                    },
                },
            },
        })
        vim.lsp.enable('ts_ls')
        vim.lsp.config('vue_ls', {
            filetypes = { "vue" },
        })
        vim.lsp.enable('vue_ls')

        vim.lsp.config('rust_analyzer', {
            capabilities = capabilities,
            settings = {
                ["rust-analyzer"] = {
                    imports = {
                        -- one `use` per module (use std::fs::File; use std::io;)
                        -- instead of merging into use std::{fs::File, io};
                        granularity = { group = "module", enforce = true },
                        merge = { glob = false },
                        prefix = "crate",
                        preferPrelude = true,
                    },
                    completion = {
                        -- set to false to stop completions from ever adding a `use`
                        autoimport = { enable = true },
                    },
                },
            },
        })


        local cmp_select = { behavior = cmp.SelectBehavior.Select }

        cmp.setup({
            snippet = {
                expand = function(args)
                    require('luasnip').lsp_expand(args.body) -- For `luasnip` users.
                end,
            },
            mapping = cmp.mapping.preset.insert({
                ['<C-a>'] = cmp.mapping.select_prev_item(cmp_select),
                ['<C-s>'] = cmp.mapping.select_next_item(cmp_select),
                ['<Tab>'] = cmp.mapping.confirm({ select = true }),
                ["<C-Space>"] = cmp.mapping.complete(),
            }),
            sources = cmp.config.sources({
                { name = 'nvim_lsp' },
                { name = 'luasnip' }, -- For luasnip users.
            }, {
                { name = 'buffer' },
            })
        })

        vim.diagnostic.config({
            -- update_in_insert = true,
            float = {
                focusable = false,
                style = "minimal",
                border = "rounded",
                source = "always",
                header = "",
                prefix = "",
            },
        })
    end

}
