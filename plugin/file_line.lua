if vim.g.loaded_file_line then
  return
end

vim.g.loaded_file_line = true

require("file_line").setup()
