return {
  {
    "<leader>cl",
    function()
      pcall(function()
        require("lint").try_lint()
      end)
      vim.notify("Lint check complete", vim.log.levels.INFO)
    end,
    desc = "Lint buffer",
  },
}
