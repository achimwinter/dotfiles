-- Wird von ./install headless ausgeführt:
--   nvim --headless -c "luafile nvim/bootstrap.lua" -c qa
-- Installiert alles, was LazyVim sonst erst beim ersten Interaktiv-Start asynchron nachlädt
-- (Mason-Pakete wie jdtls/java-debug-adapter/js-debug-adapter/delve und Treesitter-Parser)
-- und wartet, bis es fertig ist. Beendet sich mit Fehlercode, wenn ein Pflichtpaket fehlt.



local function log(msg) io.stdout:write("    " .. msg .. "\n") end

local function main()
  local lazy = require("lazy")
  lazy.load({ plugins = { "mason.nvim", "mason-lspconfig.nvim", "nvim-lspconfig", "nvim-treesitter" } })

  -- 1. Mason: alles aus ensure_installed (inkl. Extras) + LSP-Server
  local registry = require("mason-registry")
  local done = false
  registry.refresh(function() done = true end)
  vim.wait(120000, function() return done end, 100)

  local wanted = {}
  for _, name in ipairs(LazyVim.opts("mason.nvim").ensure_installed or {}) do
    wanted[name] = true
  end
  local lsp_opts = LazyVim.opts("mason-lspconfig.nvim")
  for _, name in ipairs(lsp_opts.ensure_installed or {}) do
    wanted[name] = true
  end
  -- Pflichtpakete (Java/JS/Go-Debugging), falls Extras sie nicht schon eintragen
  for _, name in ipairs({ "jdtls", "java-debug-adapter", "java-test", "js-debug-adapter", "delve" }) do
    wanted[name] = true
  end

  local failed = {}
  for name in pairs(wanted) do
    local ok, pkg = pcall(registry.get_package, name)
    if not ok then
      -- mason-lspconfig-Namen (z.B. "lua_ls") sind keine Mason-Paketnamen -> ignorieren
      log("übersprungen (kein Mason-Paket): " .. name)
    elseif not pkg:is_installed() and not pkg:is_installing() then
      log("installiere " .. name .. " ...")
      pkg:install()
    end
  end

  vim.wait(900000, function()
    for name in pairs(wanted) do
      local ok, pkg = pcall(registry.get_package, name)
      if ok and (pkg:is_installing() or false) then return false end
    end
    return true
  end, 500)

  for _, name in ipairs({ "jdtls", "java-debug-adapter", "java-test", "js-debug-adapter", "delve" }) do
    local ok, pkg = pcall(registry.get_package, name)
    if ok and pkg:is_installed() then
      log("OK      " .. name)
    else
      log("FEHLT   " .. name)
      table.insert(failed, name)
    end
  end

  -- 2. Treesitter-Parser (braucht tree-sitter-cli + C-Compiler)
  local ts_ok, ts = pcall(require, "nvim-treesitter")
  if ts_ok and ts.install then
    local langs = LazyVim.opts("nvim-treesitter").ensure_installed or {}
    log("Treesitter-Parser: " .. #langs .. " Sprachen")
    pcall(function() ts.install(langs):wait(900000) end)
  end

  return failed

end

local ok, result = pcall(main)
if not ok then
  io.stderr:write("bootstrap.lua: " .. tostring(result) .. "\n")
  vim.cmd("cquit 1")
elseif #result > 0 then
  io.stderr:write("Fehlgeschlagen: " .. table.concat(result, ", ") .. "\n")
  vim.cmd("cquit 1")
end
