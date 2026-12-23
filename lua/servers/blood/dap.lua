local dap = require 'core.dap.registry'
local dap_helpers = require 'core.dap.helpers'

dap.record_dap {
  adapter = 'lldb',
  configurations = {
    {
      name = 'Debug (blood package)',
      program = dap_helpers.create_program_with_prompt_fallback(
        dap_helpers.create_project_executable_builder {
          cmd = 'blood',
          args = { 'build', '--dev', '--symbols' },
          manifest = 'package.blood',
          executable_pattern = 'ok: built %S+ %-> ([^\n]+)',
        }
      ),
    },
  },
}
