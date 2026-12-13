local DEFAULT_SWITCH = 'default'

---@param switch string
---@param compiler string
---@return string
local function opam_switch_create(switch, compiler)
  return table.concat({
    '{ [ -d "$HOME/.opam" ] || opam init -y --bare --no-setup; }',
    ('{ opam switch list --short | grep -qx %s || opam switch create %s %s -y; }'):format(
      switch,
      switch,
      compiler
    ),
  }, ' && ')
end

---@type LangToolchainProps
return {
  filetypes = { 'ocaml', 'dune' },
  treesitter = { 'ocaml', 'ocaml_interface' },
  deps = {
    { cmd = 'opam' },
    {
      cmd = 'ocaml',
      install_command = opam_switch_create(
        DEFAULT_SWITCH,
        'ocaml-base-compiler'
      ),
      push_to_path = '.opam/' .. DEFAULT_SWITCH .. '/bin',
    },
  },
  DEFAULT_SWITCH = DEFAULT_SWITCH,
  OPAM_SWITCH_CREATE = opam_switch_create,
}
