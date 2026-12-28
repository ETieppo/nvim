local dap = require 'core.dap.registry'

dap.record_dap {
  adapter = {
    name = 'mix_task',
    cmd = 'elixir-debug-adapter',
    deps = {
      { install_command = 'elixir-ls' },
    },
    configuration_defaults = {
      projectDir = '${workspaceFolder}',
    },
  },
  configurations = {
    {
      name = 'mix test',
      task = 'test',
      taskArgs = { '--trace' },
      startApps = true,
      requireFiles = {
        'test/**/test_helper.exs',
        'test/**/*_test.exs',
      },
    },
    {
      name = 'mix run',
      task = 'run',
      taskArgs = { '--no-halt' },
    },
  },
}
