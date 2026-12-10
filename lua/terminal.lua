local M = {}

local terminal = {
  buf = nil,
  win = nil,
  height = 12,
}

local function is_valid_buf(buf)
  return buf ~= nil and vim.api.nvim_buf_is_valid(buf)
end

local function is_valid_win(win)
  return win ~= nil and vim.api.nvim_win_is_valid(win)
end

local function terminal_is_running(buf)
  if not is_valid_buf(buf) then
    return false
  end

  local ok, job_id = pcall(vim.api.nvim_buf_get_var, buf, 'terminal_job_id')
  return ok and vim.fn.jobwait({ job_id }, 0)[1] == -1
end

local function close_terminal()
  if not is_valid_win(terminal.win) then
    terminal.win = nil
    return
  end

  vim.api.nvim_win_close(terminal.win, true)
  terminal.win = nil
end

local function open_terminal()
  if is_valid_win(terminal.win) then
    vim.api.nvim_set_current_win(terminal.win)
    vim.cmd('startinsert')
    return
  end

  vim.cmd('botright ' .. terminal.height .. 'split')
  terminal.win = vim.api.nvim_get_current_win()

  if terminal_is_running(terminal.buf) then
    vim.api.nvim_win_set_buf(terminal.win, terminal.buf)
  else
    vim.cmd('terminal')
    terminal.buf = vim.api.nvim_get_current_buf()
    vim.bo[terminal.buf].buflisted = false
  end

  vim.cmd('startinsert')
end

local function toggle_terminal()
  if is_valid_win(terminal.win) then
    close_terminal()
    return
  end

  open_terminal()
end

function M.setup()
  vim.api.nvim_create_user_command('TerminalToggle', toggle_terminal, {})
  vim.api.nvim_create_user_command('TerminalClose', close_terminal, {})

  vim.keymap.set('n', '<leader>tt', '<cmd>TerminalToggle<CR>', { desc = 'Toggle terminal' })
  vim.keymap.set('n', '<leader>tq', '<cmd>TerminalClose<CR>', { desc = 'Close terminal' })
  vim.keymap.set('t', 'jk', [[<C-\><C-n>]], { desc = 'Leave terminal mode' })
  vim.keymap.set('t', '<leader>tt', [[<C-\><C-n><cmd>TerminalToggle<CR>]], { desc = 'Toggle terminal' })
  vim.keymap.set('t', '<leader>tq', [[<C-\><C-n><cmd>TerminalClose<CR>]], { desc = 'Close terminal' })
end

return M
