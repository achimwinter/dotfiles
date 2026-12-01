-- Java: LazyVim-Extra `lang.java` kümmert sich um jdtls, java-debug-adapter, java-test und Lombok
-- (alles via Mason, keine festen Pfade). Hier nur persönliche Anpassungen.
return {
  {
    "mfussenegger/nvim-jdtls",
    opts = {
      settings = {
        java = {
          eclipse = { downloadSources = true },
          maven = { downloadSources = true },
          implementationsCodeLens = { enabled = true },
          referencesCodeLens = { enabled = true },
          references = { includeDecompiledSources = true },
        },
      },
    },
  },

  -- Formatierung mit google-java-format (ersetzt die alte, defekte Eclipse/IntelliJ-XML)
  {
    "stevearc/conform.nvim",
    opts = { formatters_by_ft = { java = { "google-java-format" } } },
  },
  {
    "mason-org/mason.nvim",
    opts = { ensure_installed = { "google-java-format" } },
  },
}
