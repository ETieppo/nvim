local lsp = require 'core.lsp.registry'
local lang_name = require('utils.helpers').get_this_directory_name()

local SERVER_VERSION = '0.5.5'
local SERVER_JAR = vim.fs.joinpath(
  vim.fn.stdpath 'data',
  'groovy_language_server',
  ('gls-%s.jar'):format(SERVER_VERSION)
)

lsp.record_lsp {
  cmd = { 'java', '-Xmx2g', '-jar', SERVER_JAR },
  filetypes = { lang_name },
  root_markers = {
    'settings.gradle',
    'build.gradle',
    'pom.xml',
    'Jenkinsfile',
    '.git',
  },
  deps = {
    {
      cmd = 'groovy-language-server',
      check_cmd = ("test -f '%s'"):format(SERVER_JAR),
      depends_on = 'java',
      os = {
        unix = ("curl -fsSL --create-dirs -o '%s' https://github.com/albertocavalcante/gvy/releases/download/v%s/gls-%s.jar"):format(
          SERVER_JAR,
          SERVER_VERSION,
          SERVER_VERSION
        ),
      },
    },
  },
}
