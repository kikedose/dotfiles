local function oxlint_conf_mentions_typescript(root_dir)
  if not root_dir then
    return false
  end
  local fn = vim.fs.joinpath(root_dir, '.oxlintrc.json')
  if vim.fn.filereadable(fn) == 0 then
    return false
  end
  for line in io.lines(fn) do
    if line:find('typescript') then
      return true
    end
  end
  return false
end

local function has_vite_plus_lint(fname)
  local vite_cfg = vim.fs.find('vite.config.ts', { path = fname, upward = true })[1]
  if not vite_cfg or vim.fn.filereadable(vite_cfg) == 0 then
    return nil
  end
  for line in io.lines(vite_cfg) do
    if line:find('lint%s*:') then
      return vim.fs.dirname(vite_cfg)
    end
  end
  return nil
end

---@type vim.lsp.Config
return {
  cmd = function(dispatchers, config)
    local cmd = { 'oxlint', '--lsp' }
    if (config or {}).root_dir then
      for _, name in ipairs { 'oxlint', 'vp' } do
        local local_cmd = vim.fs.joinpath(config.root_dir, 'node_modules/.bin', name)
        if vim.fn.executable(local_cmd) == 1 then
          cmd = name == 'vp' and { local_cmd, 'lint', '--lsp' } or { local_cmd, '--lsp' }
          return vim.lsp.rpc.start(cmd, dispatchers)
        end
      end
    end
    if vim.fn.executable('oxlint') == 0 and vim.fn.executable('vp') == 1 then
      cmd = { 'vp', 'lint', '--lsp' }
    end
    return vim.lsp.rpc.start(cmd, dispatchers)
  end,
  filetypes = {
    'javascript',
    'javascriptreact',
    'typescript',
    'typescriptreact',
    'vue',
    'svelte',
    'astro',
  },
  root_dir = function(bufnr, on_dir)
    local fname = vim.api.nvim_buf_get_name(bufnr)
    local root = vim.fs.root(fname, {
      '.oxlintrc.json',
      '.oxlintrc.jsonc',
      'oxlint.config.ts',
      'package.json',
    }) or has_vite_plus_lint(fname)
    on_dir(root)
  end,
  on_attach = function(client, bufnr)
    vim.api.nvim_buf_create_user_command(bufnr, 'LspOxlintFixAll', function()
      client:exec_cmd({
        title = 'Apply Oxlint automatic fixes',
        command = 'oxc.fixAll',
        arguments = { { uri = vim.uri_from_bufnr(bufnr) } },
      })
    end, {
      desc = 'Apply Oxlint automatic fixes',
    })
  end,
  settings = {
    -- run = 'onType',
    -- configPath = nil,
    -- tsConfigPath = nil,
    -- unusedDisableDirectives = 'allow',
    -- typeAware = false,
    -- disableNestedConfig = false,
    -- fixKind = 'safe_fix',
  },
  before_init = function(init_params, config)
    local settings = config.settings or {}
    local has_tsgolint = vim.fn.executable('tsgolint') == 1
    if not has_tsgolint and (config or {}).root_dir then
      local local_cmd = vim.fs.joinpath(config.root_dir, 'node_modules/.bin', 'tsgolint')
      has_tsgolint = vim.fn.executable(local_cmd) == 1
    end
    if settings.typeAware == nil and has_tsgolint then
      local ok, res = pcall(oxlint_conf_mentions_typescript, config.root_dir)
      if ok and res then
        settings = vim.tbl_extend('force', settings, { typeAware = true })
      end
    end
    local init_options = config.init_options or {}
    init_options.settings = vim.tbl_extend('force', init_options.settings or {} --[[@as table]], settings)

    init_params.initializationOptions = init_options
  end,
}
