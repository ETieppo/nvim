local plugins = require 'deps.plugins'

---@class SlimlineSpinnerProps
---@field tokens table<integer|string, boolean>
---@field frame integer
---@field timer? uv.uv_timer_t

plugins.record {
  'sschleemilch/slimline.nvim',
  event = 'VeryLazy',
  config = function()
    local frames = {
      'ᗧ• • •🍒      ',
      'ᗧ• • •🍒      ',
      'ᗧ• • •🍒      ',

      '  ᗧ • 🍒       ',
      '  ᗧ • 🍒       ',
      '  ᗧ • 🍒       ',

      '    ᗧ 🍒      ᗣ',
      '    ᗧ 🍒      ᗣ',
      '    ᗧ 🍒      ᗣ',
      '    ᗧ 🍒      ᗣ',
      '    ᗧ 🍒      ᗣ',

      '    ᗧ 🍒     ᗣ ',
      '    ᗧ 🍒     ᗣ ',
      '    ᗧ 🍒     ᗣ ',
      '    ᗧ 🍒     ᗣ ',
      '    ᗧ 🍒     ᗣ ',

      '   ᗤ  🍒    ᗣ  ',
      '   ᗤ  🍒    ᗣ  ',
      '   ᗤ  🍒    ᗣ  ',

      '  ᗤ   🍒    ᗣ  ',
      '  ᗤ   🍒    ᗣ  ',
      '  ᗤ   🍒    ᗣ  ',

      ' ᗤ    🍒    ᗣ  ',
      ' ᗤ    🍒    ᗣ  ',
      ' ᗤ    🍒    ᗣ  ',
      'ᗤ     🍒    ᗣ  ',
      'ᗤ     🍒    ᗣ  ',
      'ᗤ     🍒    ᗣ  ',
    }
    ---@type SlimlineSpinnerProps
    local spinner = { tokens = {}, frame = 1, timer = nil }

    local function stop_timer()
      if spinner.timer then
        require('utils.uv_handle').close(spinner.timer)
        spinner.timer = nil
        vim.cmd 'redrawstatus'
      end
    end

    vim.api.nvim_create_autocmd('LspProgress', {
      group = vim.api.nvim_create_augroup(
        'slimline-lsp-progress',
        { clear = true }
      ),
      callback = function(ev)
        local value = ev.data and ev.data.params and ev.data.params.value
        local token = ev.data and ev.data.params and ev.data.params.token
        if not value or not token then return end

        if value.kind == 'begin' then
          spinner.tokens[token] = true
        elseif value.kind == 'end' then
          spinner.tokens[token] = nil
        end

        local active = next(spinner.tokens) ~= nil
        if active and not spinner.timer then
          spinner.timer = vim.uv.new_timer()
          spinner.timer:start(
            0,
            120,
            vim.schedule_wrap(function()
              if not next(spinner.tokens) or #vim.lsp.get_clients() == 0 then
                spinner.tokens = {}
                stop_timer()
                return
              end
              spinner.frame = (spinner.frame % #frames) + 1
              vim.cmd 'redrawstatus'
            end)
          )
        elseif not active then
          stop_timer()
        end
      end,
    })

    ---@type table<string, boolean>
    local hidden_lsp_names = {}
    for lang_name in pairs(require('core.toolchain.index').get_langs()) do
      hidden_lsp_names[lang_name] = false
    end

    local slimline_highlights = require 'slimline.highlights'
    local render_component = slimline_highlights.hl_component
    slimline_highlights.hl_component = function(content, ...)
      if content.secondary == '' then content.secondary = nil end
      return render_component(content, ...)
    end

    require('slimline').setup {
      configs = {
        filetype_lsp = { map_lsps = hidden_lsp_names },
      },
      components = {
        center = {
          function()
            if next(spinner.tokens) then return frames[spinner.frame] end
            return ''
          end,
        },
      },
    }
  end,
}
