local M = {}

---Read the version shipped with the configuration.
---@return string
function M.get()
  local path = vim.api.nvim_get_runtime_file("VERSION", false)[1]
  if not path then
    return "unknown"
  end

  local ok, lines = pcall(vim.fn.readfile, path)
  if not ok or not lines[1] then
    return "unknown"
  end

  return vim.trim(lines[1])
end

vim.api.nvim_create_user_command("PerpendVersion", function()
  vim.notify("Perpend " .. M.get(), vim.log.levels.INFO)
end, { desc = "Show the Perpend version" })

return M
