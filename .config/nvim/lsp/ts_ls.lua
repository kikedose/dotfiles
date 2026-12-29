return {
  on_attach = on_attach,
  init_options = { hostInfo = 'neovim' },
  cmd = { 'typescript-language-server', '--stdio' },
  filetypes = {
    'javascript',
    'javascriptreact',
    'javascript.jsx',
    'typescript',
    'typescriptreact',
    'typescript.tsx',
  },
  root_markers = { 'tsconfig.json', 'jsconfig.json', 'package.json', '.git' },
  settings = {
    diagnostics = {
      ignoredCodes = {
        -- These hints are redundant with tsconfig or linter rules

        6133, -- declared but its value is never read
        6192, -- all imports in import declaration are unused
        6196, -- declared but never used (e.g. types)
        6198, -- all destructured elements are unused
      },
    },
  },
}
