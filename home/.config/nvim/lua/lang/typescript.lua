-- TypeScript and JavaScript (including React / JSX / TSX)

local prettier = { 'prettier' }

return {
  servers = {
    vtsls = {
      settings = {
        typescript = {
          inlayHints = {
            parameterNames = { enabled = 'literals' },
            parameterTypes = { enabled = true },
            variableTypes = { enabled = false },
            propertyDeclarationTypes = { enabled = true },
            functionLikeReturnTypes = { enabled = true },
            enumMemberValues = { enabled = true },
          },
          updateImportsOnFileMove = { enabled = 'always' },
        },
        javascript = {
          updateImportsOnFileMove = { enabled = 'always' },
        },
        vtsls = {
          autoUseWorkspaceTsdk = true, -- use the project's own TypeScript version when present
        },
      },
    },
    -- Only starts in projects that have an eslint config
    eslint = {},
  },
  tools = { 'prettier' },
  formatters = {
    javascript = prettier,
    javascriptreact = prettier,
    typescript = prettier,
    typescriptreact = prettier,
  },
  parsers = { 'javascript', 'typescript', 'tsx', 'jsdoc' },
}
