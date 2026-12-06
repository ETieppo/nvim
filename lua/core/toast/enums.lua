local M = {}

---@enum ToastLevelEnum
M.ToastLevelEnum = {
  error = 'error',
  warn = 'warn',
  info = 'info',
  debug = 'debug',
  trace = 'trace',
  success = 'success',
}

---@enum ToastEventEnum
M.ToastEventEnum = {
  undo_limit_reached = 'ToastUndoLimitReached',
  buffer_not_modifiable = 'ToastBufferNotModifiable',
}

---@enum UndoLimitEnum
M.UndoLimitEnum = {
  oldest = 'oldest',
  newest = 'newest',
}

return M
