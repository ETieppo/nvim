local test = require 'core.test.registry'

test.record_test_adapter {
  'sidlatau/neotest-dart',
  module = 'neotest-dart',
  opts = {
    command = 'flutter',
    use_lsp = false,
  },
}
