local lsp = require 'core.lsp.registry'
local toolchain = require 'servers.r.toolchain'

local CRAN_REPOSITORY = 'https://cloud.r-project.org'

lsp.record_lsp {
  cmd = {
    'R',
    '--no-echo',
    '-e',
    'languageserver::run()',
  },
  filetypes = toolchain.filetypes,
  root_markers = { 'DESCRIPTION', '.Rprofile', '.git' },
  deps = {
    {
      cmd = 'languageserver',
      depends_on = 'R',
      check_cmd = "R --no-echo -e 'library(languageserver)'",
      install_command = table.concat {
        "R --no-echo -e '",
        'dir.create(Sys.getenv("R_LIBS_USER"), recursive = TRUE, '
          .. 'showWarnings = FALSE); ',
        (
          'install.packages("languageserver", lib = '
          .. 'Sys.getenv("R_LIBS_USER"), repos = "%s")'
        ):format(CRAN_REPOSITORY),
        "'",
      },
    },
  },
}
