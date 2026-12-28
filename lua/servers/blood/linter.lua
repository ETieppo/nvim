local lint = require 'core.linter.registry'
local storage = require 'utils.storage'

---@class BloodLintSpanProps
---@field file string
---@field line integer
---@field col integer

---@class BloodLintFindingProps
---@field rule string
---@field severity string
---@field message string
---@field suggestion? string
---@field span? BloodLintSpanProps

---@class BloodLintReportProps
---@field findings? BloodLintFindingProps[]

local LINTER_NAME = 'blood_lint'
---@type table<string, vim.diagnostic.Severity>
local LINT_SEVERITIES = {
  error = vim.diagnostic.severity.ERROR,
  warning = vim.diagnostic.severity.WARN,
  advice = vim.diagnostic.severity.HINT,
}

---@param output string
---@param buffer integer
---@return vim.Diagnostic[]
local function parse_blood_lint_output(output, buffer)
  local report = storage.decode_json(output) --[[@as BloodLintReportProps|nil]]
  local buffer_path = vim.api.nvim_buf_get_name(buffer)

  ---@type vim.Diagnostic[]
  local diagnostics = {}

  for _, finding in ipairs(report and report.findings or {}) do
    local span = finding.span
    if span and vim.endswith(buffer_path, '/' .. span.file) then
      table.insert(diagnostics, {
        lnum = span.line - 1,
        col = span.col - 1,
        severity = LINT_SEVERITIES[finding.severity]
          or vim.diagnostic.severity.INFO,
        message = finding.suggestion
            and ('%s\n%s'):format(finding.message, finding.suggestion)
          or finding.message,
        code = finding.rule,
        source = LINTER_NAME,
      })
    end
  end

  return diagnostics
end

lint.record_linter {
  linter = LINTER_NAME,
  config = {
    name = LINTER_NAME,
    cmd = 'blood',
    args = { 'lint', '--json' },
    stdin = false,
    stream = 'stdout',
    ignore_exitcode = true,
    parser = parse_blood_lint_output,
  },
}
