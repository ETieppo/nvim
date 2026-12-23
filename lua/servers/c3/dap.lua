local dap = require 'core.dap.registry'
local dap_helpers = require 'core.dap.helpers'

dap.record_dap {
  adapter = 'lldb',
  configurations = {
    {
      name = 'Debug (c3c project)',
      program = dap_helpers.create_program_with_prompt_fallback(
        dap_helpers.create_project_executable_builder {
          cmd = 'c3c',
          args = { 'build', '-O0' },
          manifest = 'project.json',
          executable_pattern = "linked to executable '(.-)'",
        }
      ),
    },
  },
}
