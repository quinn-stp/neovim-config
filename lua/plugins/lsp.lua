return {
    {
        'mason-org/mason-lspconfig.nvim',
        dependencies = {
            {'mason-org/mason.nvim', opts = {}},
            'neovim/nvim-lspconfig',
            'nvim-telescope/telescope.nvim'
        },
        opts = {
            ensure_installed = {'clangd'}
        },
        config = function(opts)
            require('mason-lspconfig').setup(opts);

            vim.lsp.config(
                'clangd',
                {
                    cmd = {
                        vim.fn.expand('$MASON/bin/clangd'),
                        '--function-arg-placeholders=false',
                        '--offset-encoding=utf-16',
                    }
                });

            local signs = {
                [vim.diagnostic.severity.ERROR] = '󰅚 ',
                [vim.diagnostic.severity.WARN] = '󰀪 ',
                [vim.diagnostic.severity.INFO] = '󰋽 ',
                [vim.diagnostic.severity.HINT] = '󰌶 '
            };

            vim.diagnostic.config({
                signs = false,
                underline = true,
                update_in_insert = true,
                severity_sort = true,
                virtual_text = {
                    spacing = 1,
                    prefix = '',
                    suffix = ' ',
                    format = function(diagnostic)
                        return signs[diagnostic.severity] .. ' ' .. diagnostic.message
                    end
                },
                float = {
                    header = nil,
                    border = 'solid',
                    focusable = true,
                }
            });

            vim.api.nvim_create_autocmd('LspAttach', {
                group = vim.api.nvim_create_augroup('lsp-buffer-setup', {});
                callback = function(args)
                    local client = assert(vim.lsp.get_client_by_id(args.data.client_id))

                    local telescope = require('telescope.builtin')

                    vim.keymap.set('n', 'K', function() vim.lsp.buf.hover({border = 'solid'}) end, { buffer = args.buf })
                    vim.keymap.set('n', 'gd', telescope.lsp_definitions, { buffer = args.buf })
                    vim.keymap.set('n', 'gi', telescope.lsp_implementations, { buffer = args.buf })
                    vim.keymap.set('n', 'go', telescope.lsp_type_definitions, { buffer = args.buf })
                    vim.keymap.set('n', 'gr', telescope.lsp_references, { buffer = args.buf })
                    if (client.name == 'clangd') then
                        vim.keymap.set('n', 'gh', function() vim.cmd('LspClangdSwitchSourceHeader') end, { buffer = args.buf })
                    end

                    vim.keymap.set('n', '<leader>rr', vim.lsp.buf.rename, { buffer = args.buf })
                    vim.keymap.set('x', '<leader>rf', function() vim.lsp.buf.format({async = true}) end, { buffer = args.buf })
                    vim.keymap.set('n', '<leader>rF', function() vim.lsp.buf.format({async = true}) end, { buffer = args.buf })
                    vim.keymap.set('n', '<leader>ra', vim.lsp.buf.code_action, { buffer = args.buf })

                    vim.keymap.set('n', 'gl', function() vim.diagnostic.open_float({border = 'solid'}) end, { buffer = args.buf })
                    vim.keymap.set('n', '[d', function() vim.diagnostic.jump({count = -1}) end, { buffer = args.buf })
                    vim.keymap.set('n', ']d', function() vim.diagnostic.jump({count = 1}) end, { buffer = args.buf })
                    vim.keymap.set('n', '[e', function() vim.diagnostic.jump({ count = -1, severity = vim.diagnostic.severity.ERROR }) end, { buffer = args.buf })
                    vim.keymap.set('n', ']e', function() vim.diagnostic.jump({ count = 1, severity = vim.diagnostic.severity.ERROR }) end, { buffer = args.buf })
                end
            });
        end,
    },
    {
        'folke/lazydev.nvim',
        ft = 'lua',
        opts = {}
    },
    {
        'saghen/blink.cmp',
        version = '1.*',
        opts = {
            keymap = {preset = 'super-tab'},
            sources = {
                default = {'lazydev', 'lsp', 'path', 'buffer'},
                providers = {
                    lazydev = {
                        name = 'LazyDev',
                        module = 'lazydev.integrations.blink',
                        score_offset = 100
                    }
                }
            }
        },
        opts_extend = {'sources.default'}
    },
	{ 'j-hui/fidget.nvim', opts = {} }
}
