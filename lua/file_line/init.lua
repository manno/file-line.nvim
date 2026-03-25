local M = {}

local group = vim.api.nvim_create_augroup("file_line", { clear = true })
local state = {
  handling = false,
}

local function stat_type(path)
  local stat = vim.uv.fs_stat(path)
  return stat and stat.type or nil
end

local function is_regular_file(path)
  return stat_type(path) == "file"
end

local function is_directory(path)
  return stat_type(path) == "directory"
end

local function parse_target(name)
  if name == "" or is_regular_file(name) or is_directory(name) then
    return nil
  end

  local file_name, line_num = name:match("^(.-):(%d+):?.*$")
  if not file_name or not is_regular_file(file_name) then
    return nil
  end

  return file_name, math.max(1, tonumber(line_num))
end

local function replace_arglist_entry(original_name, resolved_name)
  local argv = vim.fn.argv()
  if type(argv) ~= "table" or #argv == 0 then
    return
  end

  local replaced = false
  for index, arg in ipairs(argv) do
    if arg == original_name then
      argv[index] = resolved_name
      replaced = true
    end
  end

  if not replaced then
    return
  end

  local current_index = vim.fn.argidx()
  local escaped_args = {}
  for _, arg in ipairs(argv) do
    table.insert(escaped_args, vim.fn.fnameescape(arg))
  end

  vim.cmd("silent keepalt args " .. table.concat(escaped_args, " "))

  if current_index >= 0 and current_index < #argv then
    vim.cmd({ cmd = "argument", count = current_index + 1, mods = { silent = true, keepalt = true } })
  end
end

local function center_cursor(line_num)
  if vim.fn.foldlevel(line_num) > 0 then
    vim.cmd.normal({ args = { "zvzz" }, bang = true })
    return
  end

  vim.cmd.normal({ args = { "zz" }, bang = true })
end

function M.open_target(bufnr)
  if state.handling or not vim.api.nvim_buf_is_valid(bufnr) then
    return
  end

  local original_name = vim.api.nvim_buf_get_name(bufnr)
  local file_name, line_num = parse_target(original_name)
  if not file_name then
    return
  end

  state.handling = true
  local ok, err = xpcall(function()
    vim.cmd({ cmd = "edit", args = { file_name }, mods = { keepalt = true } })
    vim.api.nvim_win_set_cursor(0, { line_num, 0 })
    center_cursor(line_num)

    local current_buf = vim.api.nvim_get_current_buf()
    if vim.api.nvim_buf_is_valid(bufnr) and bufnr ~= current_buf then
      vim.api.nvim_buf_delete(bufnr, { force = true })
    end

    replace_arglist_entry(original_name, file_name)
  end, debug.traceback)
  state.handling = false

  if not ok then
    error(err)
  end
end

function M.setup()
  vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
    group = group,
    pattern = "*",
    nested = true,
    callback = function(args)
      M.open_target(args.buf)
    end,
  })

  vim.api.nvim_create_autocmd("VimEnter", {
    group = group,
    callback = function(args)
      M.open_target(args.buf)
    end,
  })
end

return M
