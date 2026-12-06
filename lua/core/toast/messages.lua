-- HACK: nvim version validation can be removed
-- created to support old versions
if vim.fn.has 'nvim-0.12' == 1 then
  local toast_enums = require 'core.toast.enums'
  local ui2 = require 'vim._core.ui2'
  local ui2_messages = require 'vim._core.ui2.messages'

  local ToastLevelEnum = toast_enums.ToastLevelEnum
  local ToastEventEnum = toast_enums.ToastEventEnum
  local UndoLimitEnum = toast_enums.UndoLimitEnum
  local native_msg_show = ui2_messages.msg_show
  local UNDO_MESSAGE_KIND = 'undo'
  local UNDO_LIMIT_PATTERN = '^Already at'
  local UNDO_OLDEST_PATTERN = '^Already at oldest'
  local ERROR_MESSAGE_KIND = 'emsg'
  local NOT_MODIFIABLE_PATTERN = '^E21:'
  ---@type table<string, ToastLevelEnum>
  local TOAST_LEVEL_BY_MESSAGE_KIND = {
    [''] = ToastLevelEnum.info,
    bufwrite = ToastLevelEnum.info,
    echo = ToastLevelEnum.info,
    echomsg = ToastLevelEnum.info,
    lua_print = ToastLevelEnum.info,
    quickfix = ToastLevelEnum.info,
    undo = ToastLevelEnum.info,
    wmsg = ToastLevelEnum.warn,
    emsg = ToastLevelEnum.error,
    echoerr = ToastLevelEnum.error,
    lua_error = ToastLevelEnum.error,
    rpc_error = ToastLevelEnum.error,
  }

  ---@param content [integer, string, integer?][]
  ---@return string
  local function content_to_text(content)
    if #content == 1 then return content[1][2] end
    local chunks = {}
    for index, chunk in ipairs(content) do
      chunks[index] = chunk[2]
    end
    return table.concat(chunks)
  end

  ---@param event ToastEventEnum
  ---@param data table
  local function emit_event(event, data)
    vim.schedule(
      function()
        vim.api.nvim_exec_autocmds('User', { pattern = event, data = data })
      end
    )
  end

  ui2.enable {
    msg = {
      targets = {
        default = 'msg',
        list_cmd = 'pager',
        shell_out = 'pager',
      },
    },
  }

  ui2_messages.msg_show = function(
    kind,
    content,
    replace_last,
    history,
    append,
    id,
    trigger
  )
    local level = TOAST_LEVEL_BY_MESSAGE_KIND[kind]
    if level == nil then
      return native_msg_show(
        kind,
        content,
        replace_last,
        history,
        append,
        id,
        trigger
      )
    end

    local text = content_to_text(content)
    if kind == UNDO_MESSAGE_KIND then
      if not text:find(UNDO_LIMIT_PATTERN) then return end
      emit_event(ToastEventEnum.undo_limit_reached, {
        limit = text:find(UNDO_OLDEST_PATTERN) and UndoLimitEnum.oldest
          or UndoLimitEnum.newest,
      })
      return
    end
    if kind == ERROR_MESSAGE_KIND and text:find(NOT_MODIFIABLE_PATTERN) then
      emit_event(ToastEventEnum.buffer_not_modifiable, {})
      return
    end
    if vim.fn.getcmdtype() ~= '' then
      return native_msg_show(
        kind,
        content,
        replace_last,
        history,
        append,
        id,
        trigger
      )
    end

    require('core.toast.renderer').show {
      message = text,
      level = level,
      id = id,
    }
  end
end
