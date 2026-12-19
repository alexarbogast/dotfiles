return {
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown" },
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "nvim-tree/nvim-web-devicons",
    },
    opts = {},
    config = function(_, opts)
      require("render-markdown").setup(opts)
      dofile(vim.g.base46_cache .. "render-markdown")
    end,
  },
}
