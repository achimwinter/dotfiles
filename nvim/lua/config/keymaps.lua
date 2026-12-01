-- Keymaps werden beim VeryLazy-Event geladen.
-- Defaults: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
--
-- Debugger: LazyVim (extra dap.core) bringt <leader>d* mit (:LazyExtras). Hier nur die
-- klassischen F-Tasten dazu, damit Stepping mit einem Tastendruck geht.
local map = vim.keymap.set
map("n", "<F5>", function() require("dap").continue() end, { desc = "Debug: Run/Continue" })
map("n", "<F9>", function() require("dap").toggle_breakpoint() end, { desc = "Debug: Toggle Breakpoint" })
map("n", "<F10>", function() require("dap").step_over() end, { desc = "Debug: Step Over" })
map("n", "<F11>", function() require("dap").step_into() end, { desc = "Debug: Step Into" })
map("n", "<F12>", function() require("dap").step_out() end, { desc = "Debug: Step Out" })
map("n", "<leader>dL", function()
  require("dap").set_breakpoint(nil, nil, vim.fn.input("Log point message: "))
end, { desc = "Logpoint" })
