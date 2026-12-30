local M = {}

local queue = {}
local active = false

local function close_win(win)
  if win and vim.api.nvim_win_is_valid(win) then
    vim.api.nvim_win_close(win, true)
  end
end

local function show_next()
  if active or #queue == 0 then
    return
  end

  if #vim.api.nvim_list_uis() == 0 then
    queue = {}
    return
  end

  -- Don't interrupt insert, visual, command-line, or terminal modes.
  if vim.fn.mode(1):sub(1, 1) ~= "n" then
    vim.defer_fn(show_next, 250)
    return
  end

  active = true
  local item = table.remove(queue, 1)

  local title = item.title or " Confirm "
  local message = "  " .. item.message .. "  "
  local hint = "  [y] yes   [n] no   [other] dismiss  "
  local width = math.max(vim.fn.strdisplaywidth(message), vim.fn.strdisplaywidth(hint), #title + 4)

  local lines = { "", message, "", hint, "" }
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].modifiable = false

  local ns = vim.api.nvim_create_namespace("orthos_prompt")
  vim.hl.range(buf, ns, "Comment", { 3, 0 }, { 3, -1 })

  local win = vim.api.nvim_open_win(buf, false, {
    relative = "editor",
    width = width,
    height = #lines,
    row = math.floor((vim.o.lines - #lines) / 2) - 1,
    col = math.floor((vim.o.columns - width) / 2),
    style = "minimal",
    border = "rounded",
    title = title,
    title_pos = "center",
    focusable = false,
    zindex = 100,
  })

  vim.cmd("redraw")
  local ok, key = pcall(vim.fn.getcharstr)
  close_win(win)
  active = false

  if not ok then
    queue = {}
    return
  end

  local lower = key:lower()
  if lower == "y" then
    if item.on_yes then
      item.on_yes()
    end
  elseif lower == "n" then
    if item.on_no then
      item.on_no()
    end
  elseif item.on_dismiss then
    item.on_dismiss()
  end

  if #queue > 0 then
    vim.schedule(show_next)
  end
end

function M.confirm(opts)
  table.insert(queue, opts)
  vim.schedule(show_next)
end

return M
