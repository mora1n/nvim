local utils = require('config.utils')

local parsers = {
  'bash', 'c', 'cpp', 'css', 'go', 'gomod', 'html',
  'javascript', 'json', 'lua', 'make',
  'markdown', 'markdown_inline', 'python', 'rust',
  'toml', 'typescript', 'vimdoc', 'vue', 'yaml',
}

return {
  'nvim-treesitter/nvim-treesitter',
  branch = 'main',
  lazy = false,
  dependencies = { 'nvim-treesitter/nvim-treesitter-context' },
  build = ':TSUpdate',
  enabled = utils.not_vscode,
  config = function()
    require('nvim-treesitter').setup()
    require('nvim-treesitter').install(parsers)

    -- Enable built-in Treesitter highlight and nvim-treesitter indent (skip >1MB files)
    vim.api.nvim_create_autocmd('FileType', {
      callback = function(args)
        local buf = args.buf
        local max_filesize = 1024 * 1024 -- 1 MB
        local ok, stats = pcall(vim.uv.fs_stat, vim.api.nvim_buf_get_name(buf))
        if ok and stats and stats.size > max_filesize then
          return
        end

        if pcall(vim.treesitter.start, buf) then
          vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end,
    })

    require('treesitter-context').setup({
      max_lines = 3,
      trim_scope = 'outer',
      mode = 'cursor',
    })

    -- Disable smartindent for Python (treesitter handles it)
    vim.api.nvim_create_autocmd('FileType', {
      pattern = 'python',
      callback = function()
        vim.opt_local.smartindent = false
        vim.opt_local.cindent = false
      end,
    })
  end,
}
