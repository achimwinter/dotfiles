-- Zusätzliche Debug-Konfigurationen. Die Adapter (js-debug-adapter, delve, java-debug-adapter ...)
-- installieren die jeweiligen LazyVim-Extras über Mason.
return {
  {
    "mfussenegger/nvim-dap",
    optional = true,
    opts = function()
      local dap = require("dap")
      local js_filetypes = { "typescript", "javascript", "typescriptreact", "javascriptreact" }

      for _, language in ipairs(js_filetypes) do
        dap.configurations[language] = dap.configurations[language] or {}
        vim.list_extend(dap.configurations[language], {
          {
            type = "pwa-node",
            request = "launch",
            name = "Debug Jest Tests",
            runtimeExecutable = "node",
            runtimeArgs = { "./node_modules/jest/bin/jest.js", "--runInBand" },
            rootPath = "${workspaceFolder}",
            cwd = "${workspaceFolder}",
            console = "integratedTerminal",
            internalConsoleOptions = "neverOpen",
          },
          {
            type = "pwa-chrome",
            request = "launch",
            name = "Chrome: localhost:3000",
            url = "http://localhost:3000",
            webRoot = "${workspaceFolder}",
          },
          {
            type = "pwa-chrome",
            request = "attach",
            name = "Chrome: attach (Port 9222)",
            port = 9222,
            webRoot = "${workspaceFolder}",
          },
        })
      end
    end,
  },
}
