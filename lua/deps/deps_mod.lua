local os_mod = require 'deps.sys'
local OsNameEnum = require('deps.enums').OsNameEnum
local InstallPlanDto = require('deps.dtos').InstallPlanDto
local helpers = require 'utils.helpers'

---@alias OsInstructionKeyProps 'unix'|'macos'|'linux'|'windows'

---@class OsInstructionProps
---@field unix? string
---@field macos? string
---@field linux? string
---@field windows? string

---@class ReleaseWrapperProps
---@field runtime string
---@field entry string

---@class ReleaseProps
---@field repo string
---@field asset_pattern string
---@field bin_subdir? string
---@field wrapper? ReleaseWrapperProps

---@class GitProps
---@field repo string
---@field build_command string
---@field bin_subdir? string

---@class ArchiveProps
---@field url string
---@field build_command? string
---@field bin_subdir? string

---@class DependsOnProps
---@field toolchain string
---@field version? string

---@alias DependsOnReferencesProps
---| string
---| DependsOnProps
---| (string|DependsOnProps)[]

---@class DepProps
---@field cmd string
---@field lang? string
---@field alternative_cmds? string[]
---@field check_cmd? string
---@field install_command? string
---@field os? OsInstructionProps
---@field depends_on? string|DependsOnProps
---@field min_version? string
---@field version? string|string[]
---@field push_env? string|string[]
---@field push_to_path? string|OsInstructionProps
---@field release? ReleaseProps
---@field git? GitProps
---@field archive? ArchiveProps
---@field supported_os? OsNameEnum[]

---@class ToolDepProps : DepProps
---@field cmd? string

---@class InstallEnvironmentProps
---@field os_name OsNameEnum|nil
---@field package_manager PackageManager|nil
---@field shell Shell
---@field has_executable fun(name: string): boolean
---@field read_command_output fun(command: string): string|nil
---@field confirm_install InstallConfirmationProps

local M = {}
---@type table<OsNameEnum, OsInstructionKeyProps[]>
local OS_INSTRUCTION_KEYS = {
  [OsNameEnum.macos] = { 'macos', 'unix' },
  [OsNameEnum.linux] = { 'linux', 'unix' },
  [OsNameEnum.windows] = { 'windows' },
}
local SHELL_CHARACTERS_PATTERN = '[%s|&;$()<>`\'"]'
local VERSION_FLAGS = { '--version', 'version', '-version' }
local VERSION_OPERATOR_PATTERN = '^([<>=~^]*)(.*)$'
local SPACED_VERSION_OPERATOR_PATTERN = '([<>=~^]+)%s+'
local HYPHEN_VERSION_RANGE_PATTERN = '%s%-%s'
local MAJOR_VERSION_PLACEHOLDER_PATTERN = '{([^{}]*)major}'
local VERSION_PART_COUNT = 3
local RELEASES_DIR_NAME = 'debug-adapters'
local BINARY_INSTALL_TEMPLATE =
  'mkdir -p "$HOME/.local/bin" && install -m 755 %s/%s "$HOME/.local/bin"'
local ARCHIVE_DOWNLOAD_STEPS = {
  'curl -fsSL -o "$temporary_dir/archive" "$url"',
  'case "$url" in *.tar.gz|*.tgz) tar -xzf "$temporary_dir/archive" '
    .. '-C "$dir" ;; *) unzip -q "$temporary_dir/archive" -d "$dir" ;; '
    .. 'esac',
}
local RELEASE_DOWNLOAD_STEPS = vim.list_extend({
  'test -n "$url"',
  'rm -rf "$dir"',
  'mkdir -p "$dir"',
}, ARCHIVE_DOWNLOAD_STEPS)

---@param package_manager_name PackageManagerNameEnum
---@param package_name string
---@return boolean
local function confirm_install(package_manager_name, package_name)
  return helpers.confirm(
    ('Install prebuilt binary %s with %s?'):format(
      package_name,
      package_manager_name
    ),
    false
  )
end

---@return InstallEnvironmentProps
local function get_live_environment()
  local os_name = os_mod.get_name()

  return {
    os_name = os_name,
    package_manager = require('deps.package_manager').detect(
      os_name,
      os_mod.has_executable
    ),
    shell = require('deps.shell').detect(
      os_name,
      vim.o.shell,
      os_mod.has_executable
    ),
    has_executable = os_mod.has_executable,
    read_command_output = os_mod.read_command_output,
    confirm_install = confirm_install,
  }
end

---@param deps DepProps[]
---@param os_name OsNameEnum|nil
---@return DepProps[]
local function filter_supported(deps, os_name)
  return vim.tbl_filter(
    ---@param dep DepProps
    ---@return boolean
    function(dep)
      return not dep.supported_os
        or vim.list_contains(dep.supported_os, os_name)
    end,
    deps
  )
end

---@param dep DepProps
---@param environment InstallEnvironmentProps
---@return boolean
local function is_present(dep, environment)
  if dep.check_cmd then
    return environment.read_command_output(dep.check_cmd) ~= nil
  end

  return environment.has_executable(dep.cmd)
    or vim.iter(dep.alternative_cmds or {}):any(environment.has_executable)
end

---@param dep DepProps
---@param environment InstallEnvironmentProps
---@return vim.Version|nil
local function find_version(dep, environment)
  for _, flag in ipairs(VERSION_FLAGS) do
    local output = environment.read_command_output(dep.cmd .. ' ' .. flag)
    local version = output and vim.version.parse(output, { strict = false })
    if version then return version end
  end

  return nil
end

---@param dep DepProps
---@return string[]
local function get_declared_versions(dep)
  return vim.list_slice(helpers.ensure_list(dep.version or {}))
end

---@param written_version string
---@return string
local function bump_last_written_part(written_version)
  ---@type integer[]
  local written_parts = {}

  for _, part in ipairs(vim.split(written_version, '.', { plain = true })) do
    local number = tonumber(part)
    if not number or #written_parts == VERSION_PART_COUNT then break end
    table.insert(written_parts, number)
  end

  if #written_parts == 0 then return written_version end

  written_parts[#written_parts] = written_parts[#written_parts] + 1
  return table.concat(written_parts, '.')
end

---@param spec string
---@return string[]
local function expand_version_spec(spec)
  if spec:find(HYPHEN_VERSION_RANGE_PATTERN) then return { spec } end

  local glued_spec = spec:gsub(SPACED_VERSION_OPERATOR_PATTERN, '%1')

  return vim.tbl_map(
    ---@param token string
    ---@return string
    function(token)
      local operator, written_version = token:match(VERSION_OPERATOR_PATTERN)
      if operator == '=' or operator == '==' then return written_version end

      if operator == '<=' then
        return '<' .. bump_last_written_part(written_version)
      end

      if operator == '>' then
        return '>=' .. bump_last_written_part(written_version)
      end

      return token
    end,
    vim.split(vim.trim(glued_spec), '%s+')
  )
end

---@param specs string[]
---@return string[]
local function expand_version_specs(specs)
  return vim.iter(specs):map(expand_version_spec):flatten():totable()
end

---@param text string
---@param dep DepProps
---@return string
local function fill_major_version_placeholder(text, dep)
  local pinned_specs = expand_version_specs(get_declared_versions(dep))
  local pinned_major = vim.iter(pinned_specs):fold(
    0,
    ---@param highest integer
    ---@param spec string
    ---@return integer
    function(highest, spec)
      local range = vim.version.range(spec)
      return range and math.max(highest, range.from.major) or highest
    end
  )

  return (
    text:gsub(
      MAJOR_VERSION_PLACEHOLDER_PATTERN,
      ---@param prefix string
      ---@return string
      function(prefix) return pinned_major > 0 and prefix .. pinned_major or '' end
    )
  )
end

---@param dep DepProps
---@param versions string[]
---@return DepProps
function M.add_required_versions(dep, versions)
  return vim.tbl_extend('force', dep, {
    version = vim.list_extend(get_declared_versions(dep), versions),
  })
end

---@param dep DepProps
---@return string[]
function M.get_required_versions(dep)
  local required_versions = get_declared_versions(dep)

  if dep.min_version then
    table.insert(required_versions, '>=' .. dep.min_version)
  end

  return required_versions
end

---@param dep DepProps
---@param environment InstallEnvironmentProps
---@return boolean
local function is_installed(dep, environment)
  if not is_present(dep, environment) then return false end

  local required_versions = M.get_required_versions(dep)
  if #required_versions == 0 then return true end

  local version = find_version(dep, environment)

  return version ~= nil
    and vim.iter(expand_version_specs(required_versions)):all(
      ---@param spec string
      ---@return boolean
      function(spec)
        local range = vim.version.range(spec)
        return range ~= nil and range:has(version)
      end
    )
end

---@param references string[]|nil
---@param shell Shell
---@return boolean
local function lacks_rc_entry(references, shell)
  return references ~= nil
    and shell.rc_file ~= nil
    and not shell:has_rc_entry(references)
end

---@param push_env string|string[]|nil
---@param shell Shell
---@return string[]
local function find_missing_env_lines(push_env, shell)
  return vim.tbl_filter(
    function(line) return lacks_rc_entry({ line }, shell) end,
    helpers.ensure_list(push_env)
  )
end

---@param source string|nil
---@param shell Shell
---@return boolean
local function lacks_path_export(source, shell)
  return source ~= nil
    and not os_mod.is_in_inherited_path(os_mod.expand_home_path(source))
    and lacks_rc_entry(shell.get_path_references(source), shell)
end

---@param cmd string
---@return string
local function get_release_dir(cmd)
  return vim.fs.joinpath(vim.fn.stdpath 'data', RELEASES_DIR_NAME, cmd)
end

---@param steps string[]
---@param source? GitProps|ArchiveProps
---@param cmd? string
---@return string
local function build_temporary_dir_command(steps, source, cmd)
  if source then
    steps = vim.list_extend(vim.list_slice(steps), { 'cd "$temporary_dir"' })
    if source.build_command then table.insert(steps, source.build_command) end

    if source.bin_subdir or not source.build_command then
      table.insert(
        steps,
        BINARY_INSTALL_TEMPLATE:format(source.bin_subdir or '.', cmd)
      )
    end
  end

  return '(temporary_dir=$(mktemp -d) && '
    .. table.concat(steps, ' && ')
    .. '; steps_status=$?; rm -rf "$temporary_dir"; exit "$steps_status")'
end

---@param cmd string
---@param release ReleaseProps
---@return string
local function build_release_command(cmd, release)
  local steps = {
    ("dir='%s'"):format(get_release_dir(cmd)),
    (
      'url=$(curl -fsSL '
      .. 'https://api.github.com/repos/%s/releases/latest | grep -oE '
      .. "'https://[^\"]+%s' | head -n 1)"
    ):format(release.repo, release.asset_pattern),
  }

  vim.list_extend(steps, RELEASE_DOWNLOAD_STEPS)

  if release.wrapper then
    local wrapper_path = '"$dir/bin/' .. cmd .. '"'

    vim.list_extend(steps, {
      'mkdir -p "$dir/bin"',
      ('printf \'#!/bin/sh\\nexec %s "%%s" "$@"\\n\' "$dir/%s" > %s'):format(
        release.wrapper.runtime,
        release.wrapper.entry,
        wrapper_path
      ),
      'chmod +x ' .. wrapper_path,
    })
  end

  return build_temporary_dir_command(steps)
end

---@param cmd string
---@param git GitProps
---@return string
local function build_git_command(cmd, git)
  return build_temporary_dir_command({
    ('git clone --depth 1 https://github.com/%s.git "$temporary_dir"'):format(
      git.repo
    ),
  }, git, cmd)
end

---@param cmd string
---@param archive ArchiveProps
---@return string
local function build_archive_command(cmd, archive)
  local steps = { ("url='%s'"):format(archive.url), 'dir="$temporary_dir"' }
  vim.list_extend(steps, ARCHIVE_DOWNLOAD_STEPS)
  return build_temporary_dir_command(steps, archive, cmd)
end

---@param dep DepProps
---@param environment InstallEnvironmentProps
---@return string
local function select_instruction(dep, environment)
  local by_os = dep.os or {}

  for _, key in ipairs(OS_INSTRUCTION_KEYS[environment.os_name] or {}) do
    if by_os[key] ~= nil then return by_os[key] end
  end

  if environment.os_name ~= OsNameEnum.windows then
    if dep.release then return build_release_command(dep.cmd, dep.release) end
    if dep.git then return build_git_command(dep.cmd, dep.git) end
    if dep.archive then return build_archive_command(dep.cmd, dep.archive) end
  end

  return dep.install_command or dep.cmd
end

---@param dep DepProps
---@param environment InstallEnvironmentProps
---@return string|nil command
---@return PackageManager|nil package_manager
local function build_install_command(dep, environment)
  local instruction =
    fill_major_version_placeholder(select_instruction(dep, environment), dep)
  if instruction:find(SHELL_CHARACTERS_PATTERN) then return instruction, nil end
  if not environment.package_manager then return nil, nil end

  local resolution = environment.package_manager:resolve(
    instruction,
    environment.read_command_output,
    environment.confirm_install
  )
  if not resolution then return nil, nil end

  return resolution.package_manager:build_install_command(
    resolution.package_name
  ),
    resolution.package_manager
end

---@param dep DepProps
---@return string|nil
local function get_extracted_env_path(dep)
  local input = dep.push_to_path
  if not input then return nil end
  local path = type(input) == 'string' and input or input[os_mod.get_name()]
  return path and fill_major_version_placeholder(path, dep)
end

---@param deps DepProps[]
---@param environment? InstallEnvironmentProps
---@return DepProps[]
function M.find_missing(deps, environment)
  local active_environment = environment or get_live_environment()

  return vim.tbl_filter(
    ---@param dep DepProps
    ---@return boolean
    function(dep)
      local shell = active_environment.shell
      return not is_installed(dep, active_environment)
        or lacks_path_export(get_extracted_env_path(dep), shell)
        or #find_missing_env_lines(dep.push_env, shell) > 0
    end,
    filter_supported(deps, active_environment.os_name)
  )
end

---@param deps DepProps[]
---@param moves_to_front? boolean
function M.add_to_session_path(deps, moves_to_front)
  for _, dep in ipairs(filter_supported(deps, os_mod.get_name())) do
    local path = get_extracted_env_path(dep)
    if path then
      os_mod.add_to_path(os_mod.expand_home_path(path), moves_to_front)
    end

    if dep.release then
      os_mod.add_to_path(
        vim.fs.joinpath(
          get_release_dir(dep.cmd),
          dep.release.bin_subdir or 'bin'
        ),
        moves_to_front
      )
    end
  end
end

---@param lang_name string
---@param deps ToolDepProps[]
---@param default_cmd? string
---@return DepProps[]
function M.normalize_deps(lang_name, deps, default_cmd)
  for _, dep in ipairs(deps) do
    dep.cmd = dep.cmd or default_cmd
    if not dep.cmd then error(lang_name .. ': dep without cmd') end
    dep.lang = dep.lang or lang_name
  end

  M.add_to_session_path(deps)
  ---@cast deps DepProps[]
  return deps
end

---@param recorded_deps table<string, DepProps[]>
---@param lang_name string
---@param tool_cmd string|nil
---@param deps ToolDepProps[]|nil
function M.record_tool_deps(recorded_deps, lang_name, tool_cmd, deps)
  recorded_deps[lang_name] = vim.list_extend(
    recorded_deps[lang_name] or {},
    M.normalize_deps(lang_name, deps or {
      {},
    }, tool_cmd)
  )
end

---@param deps DepProps[]
---@param environment InstallEnvironmentProps
---@return InstallPlanDto
function M.plan(deps, environment)
  local plan = InstallPlanDto.new()
  local shell = environment.shell
  ---@type table<string, boolean>
  local exported_entries = {}

  for _, dep in ipairs(filter_supported(deps, environment.os_name)) do
    local install_command, package_manager = nil, nil
    local installed = is_installed(dep, environment)
    if not installed then
      install_command, package_manager = build_install_command(dep, environment)
    end

    local label = (dep.lang or dep.cmd):upper()
    local path_source = get_extracted_env_path(dep)
    local reachable = installed or install_command ~= nil
    local env_lines = reachable
        and vim.tbl_filter(
          function(line) return not exported_entries[line] end,
          find_missing_env_lines(dep.push_env, shell)
        )
      or {}
    local exports_path = reachable
      and not exported_entries[path_source or '']
      and lacks_path_export(path_source, shell)
    ---@type string[]
    local steps = {}

    for _, env_line in ipairs(env_lines) do
      exported_entries[env_line] = true
    end

    if #env_lines > 0 then
      table.insert(steps, shell:build_rc_append(label, env_lines))
      table.insert(steps, shell:build_rc_source())
    end

    if install_command then table.insert(steps, install_command) end

    if path_source and exports_path then
      exported_entries[path_source] = true
      table.insert(steps, shell:build_path_export(label, path_source))
    end

    if path_source and shell.rc_file and (install_command or exports_path) then
      table.insert(steps, shell:build_rc_source())
    end

    local command = #steps > 0 and shell:chain(steps) or nil
    if command then
      table.insert(plan.commands, command)
      plan.uses_package_manager = plan.uses_package_manager
        or package_manager ~= nil
    else
      table.insert(installed and plan.installed or plan.skipped, dep.cmd)
    end
  end

  if plan.uses_package_manager and environment.package_manager then
    plan.commands = vim.list_extend(
      environment.package_manager:get_bootstrap_commands(),
      plan.commands
    )
  end

  return plan
end

---@param plan InstallPlanDto
local function notify_plan(plan)
  if #plan.installed > 0 then
    vim.notify('Already installed: ' .. table.concat(plan.installed, ', '))
  end

  if #plan.skipped > 0 then
    vim.notify(
      'No install command (manual intervention needed): '
        .. table.concat(plan.skipped, ', '),
      vim.log.levels.WARN
    )
  end
end

---@param deps DepProps[]
---@param on_installed? fun()
function M.install(deps, on_installed)
  local environment = get_live_environment()
  local plan = M.plan(deps, environment)

  if #plan.commands == 0 and #plan.skipped == 0 then
    vim.notify('All dependencies installed.', vim.log.levels.INFO)
    if on_installed then on_installed() end
    return
  end

  notify_plan(plan)
  if #plan.commands == 0 then return end

  environment.shell:run_in_terminal(plan.commands, function()
    os_mod.clear_cache()
    M.add_to_session_path(deps)
    if on_installed and #M.find_missing(deps) == 0 then on_installed() end
  end)
end

return M
