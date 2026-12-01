-- Datei-Explorer: LazyVim nutzt seit v14 standardmäßig snacks.explorer (statt neo-tree).
-- Versteckte und ignorierte Dateien anzeigen (wie vorher bei neo-tree).
return {
  {
    "folke/snacks.nvim",
    opts = {
      picker = {
        sources = {
          explorer = { hidden = true, ignored = true },
        },
      },
    },
  },
}
