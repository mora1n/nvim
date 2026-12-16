local utils = require('config.utils')

return {
  {
    'saghen/blink.cmp',
    optional = true,
  },
  {
    name = 'native-lsp',
    dir = vim.fn.stdpath('config'),
    event = utils.events.file,
    enabled = utils.not_vscode,
    config = function()
      local capabilities = utils.get_lsp_capabilities()

      vim.lsp.config('*', {
        capabilities = capabilities,
        flags = { debounce_text_changes = 150 },
      })

      local lsp_augroup = vim.api.nvim_create_augroup('NativeLspAttach', { clear = true })
      vim.api.nvim_create_autocmd('LspAttach', {
        group = lsp_augroup,
        callback = function(args)
          local client = vim.lsp.get_client_by_id(args.data.client_id)
          utils.setup_lsp_keymaps(args.buf)
          if client then
            utils.setup_lsp_highlight(client, args.buf)
          end
        end,
      })

      local servers = {
        { name = 'ty', bin = 'ty' },
        { name = 'lua_ls', bin = 'lua-language-server' },
      }
      for _, server in ipairs(servers) do
        if vim.fn.executable(server.bin) == 1 then
          vim.lsp.enable(server.name)
        end
      end

      -- Diagnostic configuration
      vim.diagnostic.config({
        virtual_text = { prefix = '●', source = 'if_many' },
        signs = {
          text = {
            [vim.diagnostic.severity.ERROR] = ' ',
            [vim.diagnostic.severity.WARN] = ' ',
            [vim.diagnostic.severity.HINT] = ' ',
            [vim.diagnostic.severity.INFO] = ' ',
          },
        },
        underline = true,
        update_in_insert = false,
        severity_sort = true,
        float = { border = utils.border, source = 'always' },
      })
    end,
  },
}
