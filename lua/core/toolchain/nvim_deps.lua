local helpers = require 'utils.helpers'
local deps_mod = require 'deps.deps_mod'
local deps_command = require 'deps.commands'
local os_mod = require 'deps.sys'
local profile = require 'deps.profile'
local OsNameEnum = require('deps.enums').OsNameEnum

local DEPS_USER_COMMAND_NAME = 'Deps'
local HOMEBREW_INSTALL_COMMAND =
  '/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"'

---@type table<string, table<string, string>>
local SOLOIST_ARCHIVE_BY_OS_AND_MACHINE = {
  [OsNameEnum.linux] = {
    aarch64 = 'arm64',
    armv7l = 'arm32',
    x86_64 = 'x86_64',
  },
  [OsNameEnum.macos] = { arm64 = 'osx_arm64' },
}
local archives = SOLOIST_ARCHIVE_BY_OS_AND_MACHINE[os_mod.get_name() or '']
local archive = archives and archives[vim.uv.os_uname().machine]

---@type DepProps[]
local nvim_deps = {
  {
    cmd = 'brew',
    supported_os = {
      OsNameEnum.linux,
      OsNameEnum.macos,
    },
    push_to_path = {
      linux = '/home/linuxbrew/.linuxbrew/bin',
      macos = '/opt/homebrew/bin',
    },
    install_command = HOMEBREW_INSTALL_COMMAND,
  },
  { cmd = 'git' },
  { cmd = 'gh', os = { unix = 'github-cli', macos = 'gh' } },
  { cmd = 'rg', install_command = 'ripgrep' },
  { cmd = 'fd' },
  {
    cmd = 'cc',
    alternative_cmds = { 'gcc', 'clang' },
    install_command = 'gcc',
    os = { macos = 'xcode-select --install' },
  },
  {
    cmd = 'tree-sitter',
    os = { unix = 'tree-sitter-cli', macos = 'tree-sitter' },
  },
  {
    cmd = 'lldb-dap',
    install_command = 'llvm',
    os = { unix = 'lldb', macos = 'llvm' },
  },
  {
    cmd = 'pixterm',
    depends_on = 'go',
    push_env = 'export GOPATH="$HOME/.go"',
    push_to_path = '.go/bin',
    install_command = 'go install github.com/eliukblau/pixterm/cmd/pixterm@latest',
  },
}

---@type RecordedLangProps
local nvim_lang = {
  lang = 'nvim',
  lsps = { 'nvim' },
  deps = nvim_deps,
}

local function notify_missing_nvim_deps()
  deps_command.notify_missing_deps {
    title = 'Neovim setup',
    subject = 'Neovim',
    missing_deps = deps_mod.find_missing(
      require('core.toolchain.language').resolve_lang_deps(nvim_lang).deps
    ),
    install_command = ':' .. DEPS_USER_COMMAND_NAME .. ' i',
  }
end

if profile.is_max_profile() then
  vim.list_extend(nvim_deps, {
    { cmd = 'pandoc' },
    { cmd = 'magick', install_command = 'imagemagick' },
  })
  if archive then
    vim.list_extend(nvim_deps, {
      {
        cmd = 'soloist',
        archive = {
          url = ('https://soloist-builds.spotifycdn.com/soloist_release_%s.tar.gz'):format(
            archive
          ),
          build_command = 'mkdir -p "$HOME/.local/bin" && install -m 755 soloist "$HOME/.local/bin/soloist"',
        },
      },
      {
        cmd = 'soloist_mpris_adapter',
        depends_on = 'cargo',
        supported_os = {
          OsNameEnum.linux,
          OsNameEnum.macos,
        },
        install_command = ('cargo install --locked --git https://github.com/etieppo/%s --root "$HOME/.local"'):format 'soloist_mpris_adapter',
      },
    })
  end
end

deps_mod.add_to_session_path(nvim_deps)

deps_command.create_deps_user_command {
  name = DEPS_USER_COMMAND_NAME,
  desc = 'Install minimal needed dependencies X_X',
  subcommands = {
    install = {
      short = 'i',
      run = function()
        deps_mod.install(
          require('core.toolchain.language').resolve_lang_deps(nvim_lang).deps
        )
      end,
    },
  },
}

helpers.on_very_lazy(notify_missing_nvim_deps)
