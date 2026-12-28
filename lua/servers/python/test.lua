local test = require 'core.test.registry'

test.record_test_adapter {
  'nvim-neotest/neotest-python',
  module = 'neotest-python',
  opts = {
    dap = { justMyCode = false },
  },
}
