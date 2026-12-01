-- End-to-End-Test für den Java-Debugger (jdtls + java-debug-adapter + nvim-dap).
-- Legt ein Mini-Projekt in /tmp an, startet jdtls, setzt einen Breakpoint, startet eine
-- Debug-Session und prüft, dass sie am Breakpoint anhält.
--
--   nvim --headless -c "luafile nvim/verify-java-debug.lua"
--
-- Exit-Code 0 = Debugger funktioniert, 1 = nicht. Braucht Java >= 21 im PATH (siehe mise).

local function out(msg) io.stdout:write(msg .. "\n") end
local function fail(msg)
  io.stderr:write("FAIL: " .. msg .. "\n")
  vim.cmd("cquit 1")
end

local function main()
  -- Eigener, eindeutiger Projektname: LazyVim leitet den jdtls-Workspace aus dem Ordnernamen ab.
  -- (vim.fn.tempname() endet immer auf "/0" und würde Workspaces verschiedener Läufe vermischen.)
  local project = "hello-debug-verify"
  vim.fn.delete(vim.fn.stdpath("cache") .. "/jdtls/" .. project, "rf")
  local dir = vim.fn.fnamemodify(vim.fn.tempname(), ":h") .. "/" .. project
  vim.fn.delete(dir, "rf")
  vim.fn.mkdir(dir .. "/.git", "p") -- .git dient jdtls als Projektwurzel
  local file = dir .. "/Hello.java"
  vim.fn.writefile({
    "public class Hello {",
    "  public static void main(String[] args) {",
    "    int answer = 40 + 2;",
    "    System.out.println(answer);",
    "  }",
    "}",
  }, file)

  vim.cmd("edit " .. file)
  out("1/5 warte auf jdtls ...")
  local client
  vim.wait(300000, function()
    client = vim.lsp.get_clients({ name = "jdtls", bufnr = 0 })[1]
    return client ~= nil
  end, 500)
  if not client then return fail("jdtls hat sich nicht an den Buffer angehängt") end

  local cmds = (client.server_capabilities.executeCommandProvider or {}).commands or {}
  local has = function(c) return vim.tbl_contains(cmds, c) end
  if not has("vscode.java.startDebugSession") then
    return fail("jdtls kennt vscode.java.startDebugSession nicht -> java-debug-adapter-Bundle fehlt")
  end
  out("2/5 java-debug-adapter geladen (vscode.java.startDebugSession vorhanden)")
  out("    java-test geladen: " .. tostring(has("vscode.java.test.findTestTypesAndMethods")))

  local dap = require("dap")
  local cfg
  out("3/5 warte auf Main-Class-Konfiguration ...")
  vim.wait(240000, function()
    for _, c in ipairs(dap.configurations.java or {}) do
      if c.mainClass == "Hello" then cfg = c; return true end
    end
    -- jdtls braucht evtl. einen Anstoß, bis das Projekt fertig geladen ist
    pcall(function() require("jdtls.dap").setup_dap_main_class_configs() end)
    return false
  end, 3000)
  if not cfg then return fail("keine Debug-Konfiguration für die Klasse Hello gefunden") end

  -- Beim Kaltstart indiziert/baut jdtls erst (1-3 Minuten) und beantwortet Debug-Anfragen erst danach.
  -- Deshalb abwarten, bis die JVM-Auflösung antwortet; sonst bricht dap.run() mit
  -- "Could not resolve java executable" ab.
  out("    warte, bis jdtls das Projekt gebaut hat ...")
  local ready = false
  for _ = 1, 30 do
    local res
    client:request("workspace/executeCommand", {
      command = "vscode.java.resolveJavaExecutable",
      arguments = { cfg.mainClass, cfg.projectName },
    }, function(err, r) res = { err, r } end, 0)
    vim.wait(20000, function() return res ~= nil end, 200)
    if res and res[2] then ready = true; break end
  end
  if not ready then return fail("jdtls hat das Projekt nicht rechtzeitig gebaut (resolveJavaExecutable)") end

  out("4/5 setze Breakpoint (Zeile 4) und starte Debug-Session ...")
  vim.api.nvim_win_set_cursor(0, { 4, 0 })
  require("dap.breakpoints").set({}, vim.api.nvim_get_current_buf(), 4)
  dap.run(cfg)

  local stopped = vim.wait(120000, function()
    local s = dap.session()
    return s ~= nil and s.stopped_thread_id ~= nil
  end, 500)
  if not stopped then return fail("Debug-Session hat den Breakpoint nicht erreicht") end

  local line = dap.session().current_frame and dap.session().current_frame.line
  out("5/5 Breakpoint erreicht in Zeile " .. tostring(line))
  dap.terminate()
  vim.wait(3000)
  vim.lsp.stop_client(vim.lsp.get_clients({ name = "jdtls" }), true)
  vim.wait(3000)
  if line ~= 4 then return fail("angehalten in Zeile " .. tostring(line) .. " statt 4") end
  out("PASS: Java-Debugger funktioniert")
end

local ok, err = pcall(main)
if not ok then fail(tostring(err)) end
