# Servers

## A language exists only through `toolchain.lua`

> A folder in `servers/` without `toolchain.lua` is never indexed, so none of its files ever load. The folder name is the language name used by every `record_*`.

```
servers/glsl/toolchain.lua   required, makes the folder a language
servers/glsl/lsp.lua         any other .lua is a trigger module
servers/glsl/plugin.lua      spec file: loads at startup, never lazy
servers/glsl/test.lua        spec file: loads at startup, never lazy
```

## `toolchain.lua` is cached data

> It is stored as JSON in `stdpath('cache')/lang_toolchain_index.json`. Functions work on the boot that rebuilds the cache and disappear on the next one. `UPPER_SNAKE_CASE` keys are dropped, so constants can live there. The cache is rebuilt when the mtime of `servers/`, of a language folder or of its `toolchain.lua` changes. Editing `lsp.lua` does not touch the cache, and adding or removing a file does.

```lua
return {
  filetypes = { 'glsl', 'vert' },
  SHADER_STAGES = { 'vert' },
  on_attach = function() end,
}
```

## What is eager and what is lazy

> Before the first `BufReadPre`, `BufNewFile`, `StdinReadPre`, `CmdUndefined` or `VeryLazy` (`VimEnter` when headless), every toolchain is activated: deps, treesitter, docs and `filetype_rules` are recorded, and the LSPs recorded so far are enabled. A language's other modules load on the first `FileType` that matches its toolchain `filetypes` (default: the folder name). An LSP recorded after that point is enabled immediately.

```
startup        plugin.lua, test.lua
first buffer   every toolchain.lua (from the cache)
FileType glsl  lsp.lua, linter.lua, auto_cmd.lua of glsl
```

## `auto_cmd.lua` in a language works on the first buffer

> When a language loads, every new `FileType` augroup it created is executed again for the buffer that triggered the load. A `FileType` autocmd outside an augroup misses that buffer.

```lua
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('crystal-thing', { clear = true }),
  pattern = 'crystal',
  callback = function() end,
})
```

## Two different filetype lists

> The toolchain `filetypes` decide when the modules load. The LSP `filetypes` decide which buffers get the missing-deps warning. A filetype that appears only in the LSP list never loads the language's modules on its own.

```lua
filetypes = toolchain.filetypes
```

## `toolchain = false`

> The folder is not registered as a language: treesitter and docs default to nothing instead of the folder name, and there is no `:Lang` and no warning. Its modules still load on `FileType` and set up their tools, but deps recorded there are never resolved or installed.

```lua
return { toolchain = false, filetypes = { 'css', 'scss', 'less' }, doc = { 'tailwindcss' } }
```

## Where the docs come from

> The first source available wins: the `plugin_docs` directory of an installed plugin, then the installed DevDocs of `doc` (default: the folder name), then the `docs/` folder inside the language folder. Docs versioned with this config live only in that folder, and it needs no field in `toolchain.lua`: creating it is enough. `docs_ignore` only stops the DevDocs download, so set it when DevDocs has nothing for the language.

```
servers/glsl/docs/builtins.md
```

```lua
doc = 'gnu_cobol'
plugin_docs = { plugin = 'blood', directory = 'docs/guide' }
```

## Every `record_*` must be called from the language folder

> The language is the folder name of the calling file. A `record_*` call made from a helper in another folder records into that helper's folder name.

```lua
lsp.record_lsp { cmd = { 'glsl_analyzer' } }
```

## Every tool always has a dep

> Without `deps`, a tool records a bare dep with its own command: `cmd[1]` for an LSP, `config.cmd` or the linter name for a linter, `config.command` or the formatter name for a formatter, `adapter.cmd` for an inline DAP adapter. An LSP whose `cmd` is a function errors with `<lang>: dep without cmd` unless every entry in `deps` has a `cmd`.

```lua
lsp.record_lsp { cmd = function(dispatchers, config) end, deps = { { cmd = 'roslyn-language-server' } } }
```

## A bare dep borrows its declaration

> A dep that has only `cmd` is resolved through any other language that declares the same `cmd` with install info, along with every toolchain dep before it. If none declares it, the `cmd` is the package name.

```lua
deps = { { cmd = 'ruff' } }
```

## `depends_on`

> A language reference from a dep pulls that language's toolchain deps. A command reference pulls the toolchain up to that command. The `depends_on` of a toolchain also pulls the referenced language's LSP, DAP, linter and formatter deps. A version applies to the dep whose `cmd` is the reference, or to the last toolchain dep when no dep has that `cmd`. Anything that cannot be resolved shows up as `Unknown depends_on` on `:Lang i`.

```lua
depends_on = 'bun'
depends_on = 'cargo'
depends_on = { toolchain = 'zig', version = '^0.14' }
depends_on = { 'java', 'bun' }
```

## Versions

> `min_version` checks the dep's own command and means `>=`. `version`, or the version given through `depends_on`, is a `vim.version.range` spec (`>`, `>=`, `<`, `<=`, `=`, `^`, `~`) that compares only the parts written: `21` and `=21` take any 21.x, `<=21` takes 21.x and below, `>21` starts at 22. Specs separated by spaces must all hold (`>=21 <22`), and ` - ` makes a range (`21 - 22`). An invalid spec marks the dep as missing forever. A dep with the wrong version counts as missing.
>
> `{major}` in `os`, `install_command` or `push_to_path` becomes the highest major that the dep's `version` specs require, preceded by whatever is written before `major` inside the braces. With no `version`, or one that only requires major 0, the whole placeholder disappears, so the same entry installs the latest package. `min_version` never fills it. Without the placeholder, `:Lang i` runs the same install command whatever the version.

```lua
{ cmd = 'java', min_version = '21' }
{ cmd = 'zig', version = { '^0.14' } }
{ cmd = 'java', os = { macos = 'openjdk{@major}', linux = 'jdk{major}-openjdk' }, push_to_path = { macos = '/opt/homebrew/opt/openjdk{@major}/bin' } }
depends_on = { toolchain = 'java', version = '21' }
```

## Which install command runs

> The first match wins: the OS key (`macos` or `linux`, then `unix`, or `windows`), then `release`, then `git`, then `archive` (none of the three runs on Windows), then `install_command`, then `cmd`. The three share one temporary folder per dep, inside a subshell: it is removed even when a step fails, and no `cd` or variable leaks into the next dep. `git` shallow-clones `github.com/<repo>` there. `archive` downloads and extracts its `url` (`.tar.gz`/`.tgz` with tar, anything else with unzip) there. Both then run `build_command` inside that folder, and the `cmd` binary found in `bin_subdir` is copied to `~/.local/bin` (an `archive` with nothing to build defaults to its root). `release` downloads into the temporary folder and extracts into `stdpath('data')/debug-adapters/<cmd>`. A value with spaces or shell characters runs as is. A plain word goes to the package manager as `name`, then `name-git`, then `name-bin` (which asks first). When nothing resolves, the dep is reported as needing manual intervention.

```lua
{ cmd = 'zvm', os = { unix = 'curl https://www.zvm.app/install.sh | bash' } }
{ cmd = 'glslangValidator', install_command = 'glslang' }
{ cmd = 'glsl_analyzer', git = { repo = 'nolanderc/glsl_analyzer', build_command = 'zig build install --prefix "$HOME/.local"' } }
{ cmd = 'soloist', archive = { url = 'https://…/soloist_release_osx_arm64.tar.gz' } }
```

## Missing even with the binary installed

> A dep is missing until the shell rc exports its `push_to_path` (unless the path is already in the inherited PATH) and contains every `push_env` line.

```lua
{ cmd = 'cargo', push_to_path = '.cargo/bin' }
```

## The missing-deps warning

> It shows once per language per session, on that language's first `FileType`. It is skipped outside the LSP root when the LSP config sets `workspace_required`. It only knows the deps of languages already loaded, so a reference to a language that is not loaded yet counts only that language's toolchain deps. `:Lang i` loads every language first, so it can find more than the warning did.

## Several LSPs in one language

> The LSP name is the `name` given to `record_lsp`, else the toolchain `lsp`, else the folder name. A second `record_lsp` that resolves to the same name is ignored silently, so every LSP after the first needs its own `name`. All of them belong to the same language: one `:Lang i`, and a buffer matched by any of them gets the missing-deps warning.

```lua
return { lsp = 'rust-analyzer' }
lsp.record_lsp { name = 'oxlint', cmd = { 'oxlint', '--lsp' } }
```

## An LSP never starts without its server

> Neovim only checks that `cmd[1]` is executable. When no entry in `deps` has that `cmd` (a runtime such as `bun`, or a `cmd` function), the LSP starts only once none of its own `deps` is missing. A runtime is therefore never an entry in `deps`: it goes in the `depends_on` of the server's dep, and only when the server needs it to run or to be installed. Listing the runtime as a dep makes it look like the server and disables this check.

```lua
cmd = { 'bun', SERVER_SCRIPT },
deps = { { cmd = 'haxe-language-server', depends_on = 'bun', check_cmd = ("test -f '%s'"):format(SERVER_SCRIPT) } }
```

## Linters and formatters: one per filetype

> `lang` is a list of filetypes and defaults to the folder name. Each record replaces the filetype's previous tool, so the last record wins. A linter whose executable is missing is skipped without a message.

```lua
fmt.record_fmt { lang = toolchain.filetypes, formatter = 'oxfmt' }
```

## DAP adapters are checked only once

> An adapter is registered only if its `cmd` is found (and `availability_check_args` succeeds) when nvim-dap is set up, or when the DAP is recorded after that. An adapter installed later needs a restart. `configurations` and `provider` cannot both be set: setting both errors.

```lua
dap.record_dap { adapter = 'lldb', filetypes = toolchain.filetypes }
```

## Test adapters

> They only exist on the max profile. The plugin installs and loads only after `:Lang i <lang>` succeeds, which records the language in `stdpath('state')/installed_langs.json` and then asks to restart.

```lua
test.record_test_adapter { 'sidlatau/neotest-dart', module = 'neotest-dart' }
```
