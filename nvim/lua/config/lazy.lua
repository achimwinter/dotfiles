local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  spec = {
    -- LazyVim und seine Standard-Plugins
    { "LazyVim/LazyVim", import = "lazyvim.plugins" },

    -- Extras (Übersicht: :LazyExtras)
    { import = "lazyvim.plugins.extras.lang.typescript" },
    { import = "lazyvim.plugins.extras.lang.json" },
    { import = "lazyvim.plugins.extras.lang.java" }, -- jdtls + java-debug-adapter + java-test via Mason
    { import = "lazyvim.plugins.extras.lang.go" }, -- gopls + delve
    { import = "lazyvim.plugins.extras.dap.core" }, -- nvim-dap, dap-ui, virtual text
    { import = "lazyvim.plugins.extras.dap.nlua" }, -- Neovim-Lua debuggen
    { import = "lazyvim.plugins.extras.ui.mini-animate" },
    -- { import = "lazyvim.plugins.extras.ai.copilot" }, -- bei Bedarf aktivieren

    -- eigene Plugins/Overrides aus lua/plugins/
    { import = "plugins" },
  },
  defaults = {
    -- eigene Plugins werden beim Start geladen; LazyVim-Plugins sind lazy
    lazy = false,
    -- LazyVim empfiehlt version = false (neuester Commit, Versionen vieler Plugins sind veraltet)
    version = false,
  },
  install = { colorscheme = { "tokyonight", "habamax" } },
  checker = { enabled = true, notify = false }, -- prüft auf Updates, ohne bei jedem Start zu stören
  performance = {
    rtp = {
      disabled_plugins = {
        "gzip",
        "tarPlugin",
        "tohtml",
        "tutor",
        "zipPlugin",
      },
    },
  },
})
