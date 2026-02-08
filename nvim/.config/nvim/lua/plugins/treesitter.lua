-- Auto-sign treesitter parsers on macOS to prevent code signature crashes
-- See AGENTS.md "Treesitter parser crashes on macOS" for details

return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)
      -- Only set up signing on macOS
      if vim.fn.has("mac") ~= 1 then
        return opts
      end

      -- Sign parsers after installation
      vim.api.nvim_create_autocmd("User", {
        pattern = "TSInstallFinished",
        callback = function()
          local parser_dir = vim.fn.stdpath("data") .. "/site/parser"
          vim.fn.jobstart({
            "find", parser_dir, "-name", "*.so", "-exec", "codesign", "-f", "-s", "-", "{}", ";"
          }, {
            on_exit = function(_, code)
              if code == 0 then
                vim.notify("Treesitter parsers signed", vim.log.levels.INFO)
              end
            end,
          })
        end,
      })

      return opts
    end,
  },
}
