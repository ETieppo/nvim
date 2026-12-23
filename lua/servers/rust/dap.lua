local dap = require 'core.dap.registry'
local dap_helpers = require 'core.dap.helpers'
local os_mod = require 'deps.sys'
local storage = require 'utils.storage'

---@class CargoTargetProps
---@field name string
---@field kind? string[]

---@class CargoPackageProps
---@field targets? CargoTargetProps[]

---@class CargoMetadataProps
---@field packages? CargoPackageProps[]

---@param cargo string
---@param root string
---@return string[]
local function find_cargo_debug_program(cargo, root)
  local metadata = os_mod.read_program_stdout {
    cargo,
    'metadata',
    '--no-deps',
    '--format-version',
    '1',
  }
  if not metadata then return {} end

  local cargo_metadata = storage.decode_json(metadata) --[[@as CargoMetadataProps|nil]]
  if not cargo_metadata then return {} end

  for _, package in ipairs(cargo_metadata.packages or {}) do
    for _, target in ipairs(package.targets or {}) do
      if vim.list_contains(target.kind or {}, 'bin') then
        local path = root .. '/target/debug/' .. target.name
        if vim.fn.executable(path) == 1 then return { path } end
      end
    end
  end

  return {}
end

---@return string[]
local function build_rust_pretty_printer_commands()
  local sysroot =
    os_mod.read_executable_stdout('rustc', { '--print', 'sysroot' })
  if not sysroot then return {} end

  local etc = vim.trim(sysroot) .. '/lib/rustlib/etc'
  if vim.fn.isdirectory(etc) == 0 then return {} end

  return {
    ("command script import '%s/lldb_lookup.py'"):format(etc),
    ("command source -s 0 '%s/lldb_commands'"):format(etc),
  }
end

dap.record_dap {
  adapter = 'lldb',
  configurations = {
    {
      name = 'Debug (cargo)',
      program = dap_helpers.create_program_with_prompt_fallback(
        dap_helpers.create_project_executable_builder {
          cmd = 'cargo',
          args = { 'build' },
          manifest = 'Cargo.toml',
          find_executables = find_cargo_debug_program,
        }
      ),
      initCommands = build_rust_pretty_printer_commands,
    },
  },
}
