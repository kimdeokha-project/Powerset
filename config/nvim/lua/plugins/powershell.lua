return {
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      opts.ensure_installed = opts.ensure_installed or {}
      vim.list_extend(opts.ensure_installed, { "powershell-editor-services" })
    end,
  },
  {
    "neovim/nvim-lspconfig",
    opts = function(_, opts)
      local server = {
        bundle_path = vim.fn.stdpath("data") .. "/mason/packages/powershell-editor-services",
      }

      -- Neovim can launch the Microsoft Store alias even when executable() cannot detect it.
      if vim.fn.has("win32") == 1 and vim.fn.executable("pwsh") == 0 then
        local ok, process = pcall(vim.system, {
          "pwsh", "-NoProfile", "-NonInteractive", "-Command", "[Environment]::ProcessPath",
        }, { text = true })
        if ok then
          local result = process:wait(5000)
          local path = vim.trim(result.stdout or "")
          if result.code == 0 and vim.fn.executable(path) == 1 then
            server.shell = path
          end
        end
      end

      opts.servers = opts.servers or {}
      opts.servers.powershell_es = vim.tbl_extend("force", server, opts.servers.powershell_es or {})
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)
      opts.ensure_installed = opts.ensure_installed or {}
      vim.list_extend(opts.ensure_installed, { "powershell" })
    end,
  },
}
